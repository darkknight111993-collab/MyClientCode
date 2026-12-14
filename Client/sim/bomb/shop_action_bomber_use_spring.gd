# @orig_class: CShopActionBomberUseSpring
# @status: done
class_name ShopActionBomberUseSpring
extends ShopAction

var bomber: GOShopBomber = null
var target_tile: Vector2i = Vector2i.ZERO
var jump_dir_flag: int = GameplayEnums.EDirection.DIR_DOWN


# @orig_method: 0x007EF227 CShopActionBomberUseSpring::CShopActionBomberUseSpring
func _init(p_bomber: GOShopBomber = null, p_target_tile: Vector2i = Vector2i.ZERO, p_dir_flag: int = GameplayEnums.EDirection.DIR_DOWN) -> void:
	super._init()
	bomber = p_bomber
	target_tile = p_target_tile
	jump_dir_flag = p_dir_flag


# @orig_method: 0x007EF28B CShopActionBomberUseSpring::Execute
func execute(delta_ms: int) -> bool:
	var _dt: int = delta_ms
	if bomber != null:
		bomber.preview_state = GameplayEnums.EBomberState.BOMBER_WALK
		bomber.start_mount_hop(14)
		bomber.play_action_state(GOBomber.STATE_JUMP_BASE + GOBomberBase.DIR_DOWN, 14)
		bomber.emitted_sounds.append(AssetEnums.ESoundId.SOUND_SPRING)
	is_completed = true
	return true
