import React, { useCallback, useEffect, useRef, useState } from 'react';
import type { User } from 'firebase/auth';
import {
  Archive,
  ChevronRight,
  Download,
  FileCode2,
  FileImage,
  FileText,
  Folder,
  FolderPlus,
  HardDrive,
  LogOut,
  Pencil,
  RefreshCw,
  Search,
  Trash2,
  Upload,
} from 'lucide-react';
import {
  clearAccessToken,
  getAccessToken,
  googleSignIn,
  initAuth,
  logout,
} from './lib/googleAuth';
import {
  createDriveFolder,
  deleteDriveFile,
  downloadDriveFile,
  FOLDER_MIME,
  formatBytes,
  listDriveFiles,
  renameDriveFile,
  uploadDriveFile,
  type DriveFile,
} from './lib/driveApi';
import { GoogleSignInButton } from './components/GoogleSignInButton';
import { ConfirmModal } from './components/ConfirmModal';

type FilterKind = 'all' | 'folders' | 'archives' | 'images' | 'json';

interface BreadcrumbItem {
  id: string;
  name: string;
}

interface PendingConfirm {
  title: string;
  description: string;
  confirmLabel: string;
  destructive?: boolean;
  action: () => Promise<void>;
}

const FILTERS: { key: FilterKind; label: string }[] = [
  { key: 'all', label: 'All files' },
  { key: 'archives', label: 'Archives (.zip/.7z)' },
  { key: 'folders', label: 'Folders' },
  { key: 'images', label: 'Images' },
  { key: 'json', label: 'JSON' },
];

export default function App() {
  const [user, setUser] = useState<User | null>(null);
  const [needsAuth, setNeedsAuth] = useState<boolean>(true);
  const [isLoggingIn, setIsLoggingIn] = useState<boolean>(false);

  const [breadcrumbs, setBreadcrumbs] = useState<BreadcrumbItem[]>([
    { id: 'root', name: 'My Drive' },
  ]);
  const [files, setFiles] = useState<DriveFile[]>([]);
  const [nextPageToken, setNextPageToken] = useState<string | undefined>(undefined);
  const [loading, setLoading] = useState<boolean>(false);
  const [searchInput, setSearchInput] = useState<string>('');
  const [activeSearch, setActiveSearch] = useState<string>('');
  const [filter, setFilter] = useState<FilterKind>('all');

  const [notice, setNotice] = useState<string | null>(null);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const [newFolderName, setNewFolderName] = useState<string>('');
  const [showNewFolderForm, setShowNewFolderForm] = useState<boolean>(false);
  const [renamingFile, setRenamingFile] = useState<DriveFile | null>(null);
  const [renameDraft, setRenameDraft] = useState<string>('');

  const [pendingConfirm, setPendingConfirm] = useState<PendingConfirm | null>(null);
  const [confirmBusy, setConfirmBusy] = useState<boolean>(false);
  const [downloadingId, setDownloadingId] = useState<string | null>(null);

  const fileInputRef = useRef<HTMLInputElement | null>(null);
  const currentFolder = breadcrumbs[breadcrumbs.length - 1];

  useEffect(() => {
    const unsub = initAuth(
      (u) => {
        setUser(u);
        setNeedsAuth(false);
      },
      () => {
        setUser(null);
        setNeedsAuth(true);
      }
    );
    return () => unsub();
  }, []);

  const requireToken = useCallback(async (): Promise<string | null> => {
    const tok = await getAccessToken();
    if (!tok) {
      setNeedsAuth(true);
      return null;
    }
    return tok;
  }, []);

  const loadFiles = useCallback(
    async (append = false, pageToken?: string) => {
      const token = await requireToken();
      if (!token) return;

      setLoading(true);
      setErrorMsg(null);
      try {
        const res = await listDriveFiles(token, {
          folderId: currentFolder.id,
          search: activeSearch,
          filter,
          pageToken,
        });
        setFiles((prev) => (append ? [...prev, ...res.files] : res.files));
        setNextPageToken(res.nextPageToken);
      } catch (err: unknown) {
        const msg = err instanceof Error ? err.message : 'Failed to load files.';
        if (msg === 'UNAUTHORIZED') {
          clearAccessToken();
          setNeedsAuth(true);
          setErrorMsg('Your Google Drive session expired. Please sign in again.');
        } else {
          setErrorMsg(msg);
        }
      } finally {
        setLoading(false);
      }
    },
    [requireToken, currentFolder.id, activeSearch, filter]
  );

  useEffect(() => {
    if (!needsAuth) {
      void loadFiles(false);
    }
  }, [needsAuth, loadFiles]);

  const handleLogin = async () => {
    setIsLoggingIn(true);
    setErrorMsg(null);
    try {
      const res = await googleSignIn();
      setUser(res.user);
      setNeedsAuth(false);
    } catch (err: unknown) {
      setErrorMsg(
        err instanceof Error ? err.message : 'Google Sign-In could not be completed.'
      );
    } finally {
      setIsLoggingIn(false);
    }
  };

  const handleLogout = async () => {
    await logout();
    setUser(null);
    setFiles([]);
    setBreadcrumbs([{ id: 'root', name: 'My Drive' }]);
    setNeedsAuth(true);
  };

  const handleSearchSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    setActiveSearch(searchInput.trim());
  };

  const handleOpenFolder = (folder: DriveFile) => {
    setActiveSearch('');
    setSearchInput('');
    setBreadcrumbs((prev) => [...prev, { id: folder.id, name: folder.name }]);
  };

  const handleJumpBreadcrumb = (idx: number) => {
    setActiveSearch('');
    setSearchInput('');
    setBreadcrumbs((prev) => prev.slice(0, idx + 1));
  };

  const handleDownload = async (file: DriveFile) => {
    const token = await requireToken();
    if (!token) return;
    setDownloadingId(file.id);
    setErrorMsg(null);
    try {
      const blob = await downloadDriveFile(token, file);
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = file.name;
      document.body.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(url);
      setNotice(`Downloaded "${file.name}".`);
    } catch (err: unknown) {
      const msg = err instanceof Error ? err.message : 'Download failed.';
      if (msg === 'UNAUTHORIZED') {
        clearAccessToken();
        setNeedsAuth(true);
      } else {
        setErrorMsg(msg);
      }
    } finally {
      setDownloadingId(null);
    }
  };

  const runConfirmedAction = async () => {
    if (!pendingConfirm) return;
    setConfirmBusy(true);
    setErrorMsg(null);
    try {
      await pendingConfirm.action();
      setPendingConfirm(null);
      await loadFiles(false);
    } catch (err: unknown) {
      const msg = err instanceof Error ? err.message : 'Operation failed.';
      if (msg === 'UNAUTHORIZED') {
        clearAccessToken();
        setNeedsAuth(true);
        setPendingConfirm(null);
      } else {
        setErrorMsg(msg);
      }
    } finally {
      setConfirmBusy(false);
    }
  };

  const requestCreateFolder = (e: React.FormEvent) => {
    e.preventDefault();
    const trimmed = newFolderName.trim();
    if (!trimmed) return;
    setPendingConfirm({
      title: 'Create Folder in Google Drive?',
      description: `Create a new folder named "${trimmed}" inside "${currentFolder.name}"?`,
      confirmLabel: 'Create Folder',
      action: async () => {
        const token = await requireToken();
        if (!token) return;
        await createDriveFolder(token, trimmed, currentFolder.id);
        setNewFolderName('');
        setShowNewFolderForm(false);
        setNotice(`Created folder "${trimmed}".`);
      },
    });
  };

  const handleFileChosen = (e: React.ChangeEvent<HTMLInputElement>) => {
    const chosen = e.target.files?.[0];
    e.target.value = '';
    if (!chosen) return;
    setPendingConfirm({
      title: 'Upload File to Google Drive?',
      description: `Upload "${chosen.name}" (${formatBytes(String(chosen.size))}) into "${currentFolder.name}"?`,
      confirmLabel: 'Upload File',
      action: async () => {
        const token = await requireToken();
        if (!token) return;
        await uploadDriveFile(token, chosen, currentFolder.id);
        setNotice(`Uploaded "${chosen.name}" to "${currentFolder.name}".`);
      },
    });
  };

  const requestRename = (e: React.FormEvent) => {
    e.preventDefault();
    if (!renamingFile) return;
    const trimmed = renameDraft.trim();
    if (!trimmed || trimmed === renamingFile.name) {
      setRenamingFile(null);
      return;
    }
    const target = renamingFile;
    setPendingConfirm({
      title: 'Rename File in Google Drive?',
      description: `Rename "${target.name}" to "${trimmed}"?`,
      confirmLabel: 'Confirm Rename',
      action: async () => {
        const token = await requireToken();
        if (!token) return;
        await renameDriveFile(token, target.id, trimmed);
        setRenamingFile(null);
        setNotice(`Renamed "${target.name}" to "${trimmed}".`);
      },
    });
  };

  const requestDelete = (file: DriveFile) => {
    setPendingConfirm({
      title: 'Delete File from Google Drive?',
      description: `Permanently delete "${file.name}" from your Google Drive? This action cannot be undone.`,
      confirmLabel: 'Delete Permanently',
      destructive: true,
      action: async () => {
        const token = await requireToken();
        if (!token) return;
        await deleteDriveFile(token, file.id);
        setNotice(`Deleted "${file.name}".`);
      },
    });
  };

  const renderFileIcon = (file: DriveFile) => {
    if (file.mimeType === FOLDER_MIME) {
      return <Folder className="h-5 w-5 text-amber-400" />;
    }
    const lower = file.name.toLowerCase();
    if (
      lower.endsWith('.zip') ||
      lower.endsWith('.7z') ||
      lower.endsWith('.rar') ||
      lower.endsWith('.tar.gz')
    ) {
      return <Archive className="h-5 w-5 text-sky-400" />;
    }
    if (file.mimeType.startsWith('image/')) {
      return <FileImage className="h-5 w-5 text-emerald-400" />;
    }
    if (lower.endsWith('.json') || lower.endsWith('.xml') || lower.endsWith('.gd')) {
      return <FileCode2 className="h-5 w-5 text-violet-400" />;
    }
    return <FileText className="h-5 w-5 text-slate-400" />;
  };

  return (
    <div className="min-h-screen bg-slate-950 text-slate-100">
      <header className="sticky top-0 z-20 border-b border-slate-800 bg-slate-950/90 backdrop-blur-sm">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-4 px-6 py-4">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-sky-500/15 border border-sky-500/30 text-sky-400">
              <HardDrive className="h-5 w-5" />
            </div>
            <div>
              <h1 className="text-base font-semibold tracking-tight text-slate-100">
                Crazy Arcade Drive Asset Manager
              </h1>
              <p className="text-xs text-slate-400">
                Browse, download, and organize project asset packs on Google Drive
              </p>
            </div>
          </div>

          {!needsAuth && user && (
            <div className="flex items-center gap-3">
              <div className="hidden sm:block text-right">
                <div className="text-sm font-medium text-slate-200">
                  {user.displayName || 'Google User'}
                </div>
                <div className="text-xs text-slate-400">{user.email}</div>
              </div>
              {user.photoURL && (
                <img
                  src={user.photoURL}
                  alt={user.displayName || 'User'}
                  className="h-9 w-9 rounded-full border border-slate-700"
                  referrerPolicy="no-referrer"
                />
              )}
              <button
                type="button"
                onClick={handleLogout}
                className="inline-flex items-center gap-1.5 rounded-lg border border-slate-700 bg-slate-900 px-3 py-2 text-xs font-medium text-slate-300 hover:bg-slate-800 hover:text-white transition-colors cursor-pointer"
              >
                <LogOut className="h-3.5 w-3.5" />
                Sign out
              </button>
            </div>
          )}
        </div>
      </header>

      <main className="mx-auto max-w-6xl px-6 py-8">
        {needsAuth ? (
          <div className="mx-auto mt-12 max-w-lg rounded-2xl border border-slate-800 bg-slate-900/70 p-8 text-center shadow-xl">
            <div className="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-sky-500/15 border border-sky-500/30 text-sky-400">
              <HardDrive className="h-7 w-7" />
            </div>
            <h2 className="mt-5 text-xl font-semibold text-slate-100">
              Connect Your Google Drive
            </h2>
            <p className="mt-2 text-sm leading-relaxed text-slate-400">
              Sign in with Google to browse your Drive folders, download Crazy Arcade sprite
              archives, upload updated bundles, and manage project files.
            </p>

            {errorMsg && (
              <div className="mt-5 rounded-lg border border-red-500/30 bg-red-500/10 px-4 py-3 text-left text-xs text-red-300">
                {errorMsg}
              </div>
            )}

            <div className="mt-7 flex justify-center">
              <GoogleSignInButton
                onClick={handleLogin}
                disabled={isLoggingIn}
                label={isLoggingIn ? 'Signing in...' : 'Sign in with Google'}
              />
            </div>
          </div>
        ) : (
          <div className="space-y-5">
            {/* Toolbar */}
            <div className="flex flex-col gap-3 lg:flex-row lg:items-center lg:justify-between">
              <form onSubmit={handleSearchSubmit} className="relative flex-1 max-w-xl">
                <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400" />
                <input
                  type="text"
                  value={searchInput}
                  onChange={(e) => setSearchInput(e.target.value)}
                  placeholder="Search Google Drive by filename (e.g. Assets.zip, C00_A)..."
                  className="w-full rounded-xl border border-slate-800 bg-slate-900 py-2.5 pl-10 pr-24 text-sm text-slate-100 placeholder:text-slate-500 focus:border-sky-500 focus:outline-none"
                />
                <button
                  type="submit"
                  className="absolute right-1.5 top-1/2 -translate-y-1/2 rounded-lg bg-sky-600 px-3 py-1.5 text-xs font-medium text-white hover:bg-sky-500 transition-colors cursor-pointer"
                >
                  Search
                </button>
              </form>

              <div className="flex flex-wrap items-center gap-2">
                <input
                  ref={fileInputRef}
                  type="file"
                  className="hidden"
                  onChange={handleFileChosen}
                />
                <button
                  type="button"
                  onClick={() => fileInputRef.current?.click()}
                  className="inline-flex items-center gap-2 rounded-xl bg-sky-600 px-3.5 py-2 text-xs font-semibold text-white hover:bg-sky-500 transition-colors cursor-pointer"
                >
                  <Upload className="h-4 w-4" />
                  Upload File
                </button>
                <button
                  type="button"
                  onClick={() => setShowNewFolderForm((v) => !v)}
                  className="inline-flex items-center gap-2 rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2 text-xs font-medium text-slate-200 hover:bg-slate-800 transition-colors cursor-pointer"
                >
                  <FolderPlus className="h-4 w-4" />
                  New Folder
                </button>
                <button
                  type="button"
                  onClick={() => void loadFiles(false)}
                  disabled={loading}
                  className="inline-flex items-center gap-2 rounded-xl border border-slate-700 bg-slate-900 px-3.5 py-2 text-xs font-medium text-slate-200 hover:bg-slate-800 disabled:opacity-50 transition-colors cursor-pointer"
                >
                  <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
                  Refresh
                </button>
              </div>
            </div>

            {/* New folder inline drawer */}
            {showNewFolderForm && (
              <form
                onSubmit={requestCreateFolder}
                className="flex flex-wrap items-center gap-3 rounded-xl border border-slate-800 bg-slate-900/90 p-3.5"
              >
                <FolderPlus className="h-4 w-4 text-amber-400" />
                <input
                  type="text"
                  value={newFolderName}
                  onChange={(e) => setNewFolderName(e.target.value)}
                  placeholder="New folder name..."
                  className="flex-1 min-w-[200px] rounded-lg border border-slate-700 bg-slate-950 px-3 py-1.5 text-sm text-slate-100 focus:border-sky-500 focus:outline-none"
                  autoFocus
                />
                <button
                  type="submit"
                  className="rounded-lg bg-sky-600 px-3.5 py-1.5 text-xs font-semibold text-white hover:bg-sky-500 cursor-pointer"
                >
                  Create
                </button>
                <button
                  type="button"
                  onClick={() => setShowNewFolderForm(false)}
                  className="rounded-lg border border-slate-700 px-3 py-1.5 text-xs text-slate-300 hover:bg-slate-800 cursor-pointer"
                >
                  Cancel
                </button>
              </form>
            )}

            {/* Breadcrumbs + Filter bar */}
            <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
              <nav className="flex flex-wrap items-center gap-1 text-sm">
                {breadcrumbs.map((bc, idx) => (
                  <React.Fragment key={bc.id}>
                    {idx > 0 && <ChevronRight className="h-4 w-4 text-slate-600" />}
                    <button
                      type="button"
                      onClick={() => handleJumpBreadcrumb(idx)}
                      className={`rounded-md px-2 py-1 transition-colors cursor-pointer ${
                        idx === breadcrumbs.length - 1 && !activeSearch
                          ? 'bg-slate-800 font-semibold text-white'
                          : 'text-slate-400 hover:bg-slate-900 hover:text-slate-200'
                      }`}
                    >
                      {bc.name}
                    </button>
                  </React.Fragment>
                ))}
                {activeSearch && (
                  <span className="ml-2 text-xs text-sky-400">
                    Searching: &ldquo;{activeSearch}&rdquo;{' '}
                    <button
                      type="button"
                      onClick={() => {
                        setActiveSearch('');
                        setSearchInput('');
                      }}
                      className="underline hover:text-sky-300 cursor-pointer"
                    >
                      Clear
                    </button>
                  </span>
                )}
              </nav>

              <div className="flex flex-wrap items-center gap-1.5">
                {FILTERS.map((f) => (
                  <button
                    key={f.key}
                    type="button"
                    onClick={() => setFilter(f.key)}
                    className={`rounded-lg px-2.5 py-1.5 text-xs font-medium transition-colors cursor-pointer ${
                      filter === f.key
                        ? 'bg-sky-600 text-white'
                        : 'border border-slate-800 bg-slate-900 text-slate-400 hover:text-slate-200'
                    }`}
                  >
                    {f.label}
                  </button>
                ))}
              </div>
            </div>

            {notice && (
              <div className="flex items-center justify-between rounded-xl border border-emerald-500/30 bg-emerald-500/10 px-4 py-2.5 text-xs text-emerald-300">
                <span>{notice}</span>
                <button
                  type="button"
                  onClick={() => setNotice(null)}
                  className="text-emerald-200 hover:underline cursor-pointer"
                >
                  Dismiss
                </button>
              </div>
            )}

            {errorMsg && (
              <div className="flex items-center justify-between rounded-xl border border-red-500/30 bg-red-500/10 px-4 py-2.5 text-xs text-red-300">
                <span>{errorMsg}</span>
                <button
                  type="button"
                  onClick={() => setErrorMsg(null)}
                  className="text-red-200 hover:underline cursor-pointer"
                >
                  Dismiss
                </button>
              </div>
            )}

            {/* File table */}
            <div className="overflow-hidden rounded-2xl border border-slate-800 bg-slate-900/60">
              <div className="grid grid-cols-[1fr_100px_160px_140px] gap-4 border-b border-slate-800 px-5 py-3 text-xs font-semibold uppercase tracking-wider text-slate-400">
                <div>Name</div>
                <div className="text-right">Size</div>
                <div className="hidden sm:block">Modified</div>
                <div className="text-right">Actions</div>
              </div>

              {loading && files.length === 0 ? (
                <div className="px-5 py-14 text-center text-sm text-slate-400">
                  Loading Google Drive files...
                </div>
              ) : files.length === 0 ? (
                <div className="px-5 py-14 text-center text-sm text-slate-400">
                  No matching files found in this view.
                </div>
              ) : (
                <ul className="divide-y divide-slate-800/80">
                  {files.map((file) => {
                    const isFolder = file.mimeType === FOLDER_MIME;
                    const isRenaming = renamingFile?.id === file.id;
                    return (
                      <li
                        key={file.id}
                        className="grid grid-cols-[1fr_100px_160px_140px] items-center gap-4 px-5 py-3 text-sm hover:bg-slate-800/40 transition-colors"
                      >
                        <div className="flex min-w-0 items-center gap-3">
                          {renderFileIcon(file)}
                          {isRenaming ? (
                            <form
                              onSubmit={requestRename}
                              className="flex flex-1 items-center gap-2"
                            >
                              <input
                                type="text"
                                value={renameDraft}
                                onChange={(e) => setRenameDraft(e.target.value)}
                                className="flex-1 rounded-md border border-sky-500 bg-slate-950 px-2.5 py-1 text-sm text-slate-100 focus:outline-none"
                                autoFocus
                              />
                              <button
                                type="submit"
                                className="rounded-md bg-sky-600 px-2.5 py-1 text-xs font-medium text-white hover:bg-sky-500 cursor-pointer"
                              >
                                Save
                              </button>
                              <button
                                type="button"
                                onClick={() => setRenamingFile(null)}
                                className="rounded-md border border-slate-700 px-2 py-1 text-xs text-slate-300 hover:bg-slate-800 cursor-pointer"
                              >
                                Cancel
                              </button>
                            </form>
                          ) : isFolder ? (
                            <button
                              type="button"
                              onClick={() => handleOpenFolder(file)}
                              className="truncate text-left font-medium text-slate-100 hover:text-sky-400 transition-colors cursor-pointer"
                            >
                              {file.name}
                            </button>
                          ) : (
                            <span className="truncate font-medium text-slate-200">
                              {file.name}
                            </span>
                          )}
                        </div>

                        <div className="text-right text-xs text-slate-400">
                          {isFolder ? 'Folder' : formatBytes(file.size)}
                        </div>

                        <div className="hidden sm:block text-xs text-slate-400">
                          {file.modifiedTime
                            ? new Date(file.modifiedTime).toLocaleDateString()
                            : '—'}
                        </div>

                        <div className="flex items-center justify-end gap-1">
                          {!isFolder && (
                            <button
                              type="button"
                              onClick={() => void handleDownload(file)}
                              disabled={downloadingId === file.id}
                              title="Download"
                              className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-800 hover:text-sky-400 disabled:opacity-40 transition-colors cursor-pointer"
                            >
                              <Download className="h-4 w-4" />
                            </button>
                          )}
                          <button
                            type="button"
                            onClick={() => {
                              setRenamingFile(file);
                              setRenameDraft(file.name);
                            }}
                            title="Rename"
                            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-800 hover:text-amber-300 transition-colors cursor-pointer"
                          >
                            <Pencil className="h-4 w-4" />
                          </button>
                          <button
                            type="button"
                            onClick={() => requestDelete(file)}
                            title="Delete"
                            className="rounded-lg p-1.5 text-slate-400 hover:bg-slate-800 hover:text-red-400 transition-colors cursor-pointer"
                          >
                            <Trash2 className="h-4 w-4" />
                          </button>
                        </div>
                      </li>
                    );
                  })}
                </ul>
              )}

              {nextPageToken && (
                <div className="border-t border-slate-800 p-4 text-center">
                  <button
                    type="button"
                    onClick={() => void loadFiles(true, nextPageToken)}
                    disabled={loading}
                    className="rounded-xl border border-slate-700 bg-slate-900 px-4 py-2 text-xs font-medium text-slate-200 hover:bg-slate-800 disabled:opacity-50 cursor-pointer"
                  >
                    {loading ? 'Loading...' : 'Load More Files'}
                  </button>
                </div>
              )}
            </div>
          </div>
        )}
      </main>

      <ConfirmModal
        open={pendingConfirm !== null}
        title={pendingConfirm?.title ?? ''}
        description={pendingConfirm?.description ?? ''}
        confirmLabel={pendingConfirm?.confirmLabel ?? 'Confirm'}
        destructive={pendingConfirm?.destructive}
        busy={confirmBusy}
        onConfirm={() => void runConfirmedAction()}
        onCancel={() => setPendingConfirm(null)}
      />
    </div>
  );
}
