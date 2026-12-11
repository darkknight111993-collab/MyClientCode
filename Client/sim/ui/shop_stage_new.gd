# @orig_class: CShopStageNew
# @status: done
class_name ShopStageNew
extends Stage

var context: ShopContext = null
var connection_man: ShopConnectionMan = null
var order_man: ShopOrderMan = null
var play_wnd: ShopPlayWnd = null
var slot_wnd: ShopSlotWnd = null


# @orig_method: 0x00807149 CShopStageNew::CShopStageNew
func _init() -> void:
	super._init(-1)
	context = ShopContext.new()
	connection_man = ShopConnectionMan.new()
	order_man = ShopOrderMan.new()
	play_wnd = ShopPlayWnd.new()
	slot_wnd = ShopSlotWnd.new()


func on_leave() -> void:
	if play_wnd != null:
		play_wnd.close()
	if slot_wnd != null:
		slot_wnd.close()
	if connection_man != null:
		connection_man.disconnect_shop()
	super.on_leave()
