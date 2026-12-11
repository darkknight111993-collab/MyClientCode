# @orig_class: CSpecialTournamentMatchTableFinal
# @status: done
class_name SpecialTournamentMatchTableFinal
extends UIDialog

var finalist_a: String = ""
var finalist_b: String = ""
var score_a: int = 0
var score_b: int = 0
var champion: String = ""


# @orig_method: 0x0060BF08 CSpecialTournamentMatchTableFinal::CSpecialTournamentMatchTableFinal
func _init() -> void:
	super._init()
	finalist_a = ""
	finalist_b = ""
	score_a = 0
	score_b = 0
	champion = ""


# @orig_method: 0x0060B93D CSpecialTournamentMatchTableFinal::~CSpecialTournamentMatchTableFinal
func close() -> void:
	champion = ""
	super.close()


func set_final_result(p_score_a: int, p_score_b: int) -> void:
	score_a = maxi(p_score_a, 0)
	score_b = maxi(p_score_b, 0)
	if score_a > score_b:
		champion = finalist_a
	elif score_b > score_a:
		champion = finalist_b
