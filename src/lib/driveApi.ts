export interface DriveFile {
  id: string;
  name: string;
  mimeType: string;
  size?: string;
  modifiedTime?: string;
  parents?: string[];
  webViewLink?: string;
  iconLink?: string;
  trashed?: boolean;
}

export interface DriveListResponse {
  files: DriveFile[];
  nextPageToken?: string;
}

export const FOLDER_MIME = 'application/vnd.google-apps.folder';

const DRIVE_API = 'https://www.googleapis.com/drive/v3';
const DRIVE_UPLOAD_API = 'https://www.googleapis.com/upload/drive/v3';

function authHeaders(token: string, extra?: Record<string, string>): HeadersInit {
  return {
    Authorization: `Bearer ${token}`,
    ...extra,
  };
}

async function handleResponse<T>(res: Response): Promise<T> {
  if (res.status === 401) {
    throw new Error('UNAUTHORIZED');
  }
  if (!res.ok) {
    const errText = await res.text().catch(() => '');
    throw new Error(`Google Drive error (${res.status}): ${errText || res.statusText}`);
  }
  if (res.status === 204) {
    return undefined as T;
  }
  return (await res.json()) as T;
}

function escapeDriveQuery(val: string): string {
  return val.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
}

export async function listDriveFiles(
  token: string,
  opts: {
    folderId?: string;
    search?: string;
    filter?: 'all' | 'folders' | 'archives' | 'images' | 'json';
    pageToken?: string;
  } = {}
): Promise<DriveListResponse> {
  const clauses: string[] = ['trashed = false'];

  if (opts.search && opts.search.trim().length > 0) {
    clauses.push(`name contains '${escapeDriveQuery(opts.search.trim())}'`);
  } else if (opts.folderId) {
    clauses.push(`'${escapeDriveQuery(opts.folderId)}' in parents`);
  } else {
    clauses.push(`'root' in parents`);
  }

  switch (opts.filter) {
    case 'folders':
      clauses.push(`mimeType = '${FOLDER_MIME}'`);
      break;
    case 'archives':
      clauses.push(
        `(name contains '.zip' or name contains '.7z' or name contains '.tar' or name contains '.rar' or mimeType = 'application/zip')`
      );
      break;
    case 'images':
      clauses.push(`mimeType contains 'image/'`);
      break;
    case 'json':
      clauses.push(`(name contains '.json' or mimeType = 'application/json')`);
      break;
    default:
      break;
  }

  const params = new URLSearchParams({
    q: clauses.join(' and '),
    fields:
      'nextPageToken,files(id,name,mimeType,size,modifiedTime,parents,webViewLink,iconLink)',
    orderBy: 'folder,modifiedTime desc',
    pageSize: '50',
    supportsAllDrives: 'true',
    includeItemsFromAllDrives: 'true',
  });
  if (opts.pageToken) {
    params.set('pageToken', opts.pageToken);
  }

  const res = await fetch(`${DRIVE_API}/files?${params.toString()}`, {
    headers: authHeaders(token),
  });
  return handleResponse<DriveListResponse>(res);
}

export async function downloadDriveFile(token: string, file: DriveFile): Promise<Blob> {
  const res = await fetch(
    `${DRIVE_API}/files/${encodeURIComponent(file.id)}?alt=media&supportsAllDrives=true`,
    { headers: authHeaders(token) }
  );
  if (res.status === 401) {
    throw new Error('UNAUTHORIZED');
  }
  if (!res.ok) {
    const errText = await res.text().catch(() => '');
    throw new Error(`Download failed (${res.status}): ${errText || res.statusText}`);
  }
  return await res.blob();
}

export async function createDriveFolder(
  token: string,
  name: string,
  parentId?: string
): Promise<DriveFile> {
  const metadata: Record<string, unknown> = {
    name,
    mimeType: FOLDER_MIME,
  };
  if (parentId && parentId !== 'root') {
    metadata.parents = [parentId];
  }
  const res = await fetch(`${DRIVE_API}/files?fields=id,name,mimeType,modifiedTime`, {
    method: 'POST',
    headers: authHeaders(token, { 'Content-Type': 'application/json' }),
    body: JSON.stringify(metadata),
  });
  return handleResponse<DriveFile>(res);
}

export async function uploadDriveFile(
  token: string,
  file: File,
  parentId?: string
): Promise<DriveFile> {
  const metadata: Record<string, unknown> = {
    name: file.name,
    mimeType: file.type || 'application/octet-stream',
  };
  if (parentId && parentId !== 'root') {
    metadata.parents = [parentId];
  }

  const form = new FormData();
  form.append(
    'metadata',
    new Blob([JSON.stringify(metadata)], { type: 'application/json' })
  );
  form.append('file', file);

  const res = await fetch(
    `${DRIVE_UPLOAD_API}/files?uploadType=multipart&fields=id,name,mimeType,size,modifiedTime`,
    {
      method: 'POST',
      headers: authHeaders(token),
      body: form,
    }
  );
  return handleResponse<DriveFile>(res);
}

export async function renameDriveFile(
  token: string,
  fileId: string,
  newName: string
): Promise<DriveFile> {
  const res = await fetch(
    `${DRIVE_API}/files/${encodeURIComponent(fileId)}?fields=id,name,mimeType,size,modifiedTime&supportsAllDrives=true`,
    {
      method: 'PATCH',
      headers: authHeaders(token, { 'Content-Type': 'application/json' }),
      body: JSON.stringify({ name: newName }),
    }
  );
  return handleResponse<DriveFile>(res);
}

export async function deleteDriveFile(token: string, fileId: string): Promise<void> {
  const res = await fetch(
    `${DRIVE_API}/files/${encodeURIComponent(fileId)}?supportsAllDrives=true`,
    {
      method: 'DELETE',
      headers: authHeaders(token),
    }
  );
  await handleResponse<void>(res);
}

export function formatBytes(sizeStr?: string): string {
  if (!sizeStr) return '—';
  const bytes = Number(sizeStr);
  if (!Number.isFinite(bytes) || bytes < 0) return '—';
  if (bytes === 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  const exp = Math.min(Math.floor(Math.log(bytes) / Math.log(1024)), units.length - 1);
  const val = bytes / Math.pow(1024, exp);
  return `${val >= 10 || exp === 0 ? val.toFixed(0) : val.toFixed(1)} ${units[exp]}`;
}
