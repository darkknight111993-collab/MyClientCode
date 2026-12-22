# @orig_class: CMyPageDialog
# @status: done
class_name MyPageDialog
extends UIDialog

# Singleton host docking CPetWnd (left) and CMyPageWnd (right).
# Mirrors ca_part1.c: sub_812697 (layout) and sub_812A31 (ctor).

var pet_wnd: PetWnd = null
var pet_bag: PetBagDialog = null
var my_page_wnd: MyPageWnd = null
var active_pet_name: String = ""


# @orig_method: 0x00812A31 CMyPageDialog::CMyPageDialog
# @c_ref: 0x00812A31 [mode:base]
func _init() -> void:
	super._init()
	pet_wnd = PetWnd.new()
	pet_bag = PetBagDialog.new()
	my_page_wnd = MyPageWnd.new()
	active_pet_name = ""


# @orig_method: 0x00812697 CMyPageDialog::OnInit
# @c_ref: 0x00812697 [mode:base]
func compute_dock_layout(viewport_size: Vector2, pet_size: Vector2, mypage_size: Vector2) -> Dictionary:
	var total_w: float = pet_size.x + mypage_size.x
	var base_x: float = (viewport_size.x - total_w) * 0.5
	var base_y: float = (viewport_size.y - mypage_size.y) * 0.5
	return {
		"mypage_pos": Vector2(base_x + pet_size.x - 4.0, base_y),
		"pet_pos": Vector2(base_x, base_y + mypage_size.y - pet_size.y),
	}


func sync_from_context(ctx: AppContext) -> void:
	if ctx == null:
		return
	ctx.ensure_item_master_loaded()
	my_page_wnd.sync_from_context(ctx)
	pet_wnd.active_pet_id = -1
	active_pet_name = ""
	if ctx.item_inventory != null:
		pet_bag.load_from_inventory(ctx.item_inventory)
		for it: UserItem in pet_bag.pet_items:
			if it.item_sn == pet_bag.equipped_pet_sn or pet_bag.equipped_pet_sn < 0:
				pet_wnd.active_pet_id = it.item_id
				active_pet_name = ctx.resolve_item_display_name(it)
				break
	if ctx.user_pet_man != null:
		var prec: Dictionary = ctx.user_pet_man.get_active_pet_record()
		if not prec.is_empty():
			pet_wnd.is_limitless = int(prec.get("is_limitless_unsealed", 0)) != 0
			var sat_days: int = int(prec.get("satiety_days", 10))
			pet_wnd.is_sealed = (not pet_wnd.is_limitless) and sat_days <= 0
			pet_wnd.satiety = clampi(sat_days * 10, 0, pet_wnd.max_satiety)


func open_tab(tab_idx: int = 0) -> void:
	is_open = true
	visible = true
	my_page_wnd.char_selector_open = false
	if tab_idx >= 3 and tab_idx < 18:
		my_page_wnd.change_tab(tab_idx)
	else:
		my_page_wnd.change_tab(clampi(tab_idx, 0, 2 if my_page_wnd.has_guild else 1))


func close() -> void:
	my_page_wnd.char_selector_open = false
	super.close()
