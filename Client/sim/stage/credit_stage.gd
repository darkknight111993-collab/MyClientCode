# @orig_class: CCreditStage
# @status: done
class_name CreditStage
extends Stage

var scroll_offset: float = 0.0
var scroll_speed_px_per_sec: float = 36.0
var credit_page_index: int = 0
var is_credit_finished: bool = false
var credit_elapsed_ms: int = 0


# @orig_method: 0x0068F731 CCreditStage::CCreditStage
func _init() -> void:
	super._init(StageEnums.EStageId.STAGE_CREDIT)
	scroll_offset = 0.0
	credit_page_index = 0
	is_credit_finished = false
	credit_elapsed_ms = 0


# @orig_method: 0x0068F861 CCreditStage::~CCreditStage
func on_leave() -> void:
	scroll_offset = 0.0
	is_credit_finished = false
	super.on_leave()


func advance_credits(delta_ms: int, total_height: float = 1200.0) -> bool:
	if delta_ms <= 0 or is_credit_finished:
		return is_credit_finished
	credit_elapsed_ms += delta_ms
	scroll_offset += scroll_speed_px_per_sec * (float(delta_ms) / 1000.0)
	if scroll_offset >= total_height:
		is_credit_finished = true
	return is_credit_finished
