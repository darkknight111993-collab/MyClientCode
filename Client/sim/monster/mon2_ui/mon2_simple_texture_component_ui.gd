# @orig_class: CMon2SimpleTextureComponentUI
# @c_ref: ca_part1.c:sub_524FA6 (L241825 case 4, L242057 case 14, L242079 case 15, L242178 case 18)
# @status: partial
class_name Mon2SimpleTextureComponentUI
extends IMon2ResultUI

const TEX_KIND_SELF_BADGE: int = 86  # case 4 / case 18: v40[4] = 86, v74[4] = 86
const TEX_KIND_OTHER_SLOT: int = 85  # case 14: v60[4] = 85
const TEX_KIND_MODE_HEADER: int = 65 # case 15: v62[4] = 65
const FRAME_ALT_A: int = 60          # case 18: *(player + 228) != 0 -> v133 = 60
const FRAME_ALT_B: int = 59          # case 18: *(player + 232) != 0 -> v133 = 59

var texture_kind: int = TEX_KIND_SELF_BADGE # this[4]
var texture_index: int = 0                  # this[5]


# @orig_method: 0x00524FA6 CMonSeason2ResultDlg::BuildComponent (case 4/14/15/18: CMon2SimpleTextureComponentUI)
func _init(p_kind: int = TEX_KIND_SELF_BADGE, p_index: int = 0) -> void:
	super._init("simple_texture")
	texture_kind = p_kind
	texture_index = p_index


func update_from_result(result_data: Dictionary) -> void:
	texture_kind = int(result_data.get("texture_kind", texture_kind))
	texture_index = int(result_data.get("texture_index", texture_index))
	numeric_value = texture_index
