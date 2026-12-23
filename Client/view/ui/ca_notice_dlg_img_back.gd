# @orig_class: CNoticeDlgImgBack
# @c_ref: sub_5FB59C, sub_5FB728
# @port_phase: P2_UI_CORE
class_name CANoticeDlgImgBack
extends CANoticeDlg

# Direct port of CNoticeDlgImgBack (ca_part1.c:418734-418975).
# Verified C behavior:
#   - sub_5FB59C: inherits CDialogWnd with 1 CCtrlMsgView + 1 CCtrlButton;
#     if custom backdrop sprite is empty, defaults to "Etc/Dlg_Notice".
#   - sub_5FB728(img1, x1, y1, img2, x2, y2, text): places up to 2 caller-supplied
#     image sprites at caller-supplied (x, y) coordinates with auto size (0x10000000),
#     and renders body text in RGB(0, 76, 161) with vertical centering (7 - lines) / 2.

const COLOR_TEXT_DEFAULT: Color = Color8(0, 76, 161)
const VERTICAL_CENTER_MAX_LINES: int = 7

var custom_back_sprite_path: String = ASSET_BG_NOTICE
var overlay_slots: Array[Dictionary] = []
var overlay_ctrls: Array[CACtrlImage] = []


# @c_ref: sub_5FB59C (ca_part1.c:418734-418781)
func _init(p_id: int = 0, p_back_sprite: String = "") -> void:
	custom_back_sprite_path = p_back_sprite if not p_back_sprite.is_empty() else ASSET_BG_NOTICE
	super._init(p_id, ENoticeLayout.LAYOUT_SINGLE_CLOSE, custom_back_sprite_path)


# @c_ref: sub_5FB728 (ca_part1.c:418900-418975)
func set_overlay_images(
	img1_path: String,
	pos1: Vector2,
	img2_path: String = "",
	pos2: Vector2 = Vector2.ZERO
) -> void:
	overlay_slots.clear()
	if not img1_path.is_empty():
		overlay_slots.append({"path": img1_path, "pos": pos1})
	if not img2_path.is_empty():
		overlay_slots.append({"path": img2_path, "pos": pos2})


func bind_overlay_images(img_lib: CAImageLib) -> bool:
	if img_lib == null:
		return false
	for c: CACtrlImage in overlay_ctrls:
		if is_instance_valid(c):
			c.queue_free()
	overlay_ctrls.clear()
	var any_ok: bool = false
	for i: int in range(overlay_slots.size()):
		var slot: Dictionary = overlay_slots[i]
		var res: CAImageResource = img_lib.load_sprite(str(slot.get("path", "")))
		if res != null and res.is_valid():
			var ctrl := CACtrlImage.new(200 + i, slot.get("pos", Vector2.ZERO))
			ctrl.bind_image(res, slot.get("pos", Vector2.ZERO), true, false)
			add_child(ctrl)
			overlay_ctrls.append(ctrl)
			any_ok = true
	return any_ok


func set_custom_back_sprite(img_lib: CAImageLib, p_back_sprite: String) -> bool:
	custom_back_sprite_path = p_back_sprite if not p_back_sprite.is_empty() else ASSET_BG_NOTICE
	bg_sprite_path = custom_back_sprite_path
	return bind_assets(img_lib)
