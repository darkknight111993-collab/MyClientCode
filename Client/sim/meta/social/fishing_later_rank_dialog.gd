# @orig_class: CFishingLaterRankDialog
# @c_ref: myinfo_dialog_matrix.md (CFishingLaterRankDialog)
# @status: done
class_name FishingLaterRankDialog
extends UIDialog

var rank_entries: Array[Dictionary] = []


# @c_ref: CFishingLaterRankDialog::CFishingLaterRankDialog
func _init() -> void:
	super._init()
	rank_entries = []


func set_ranks(entries: Array[Dictionary]) -> void:
	rank_entries = entries.duplicate(true)
