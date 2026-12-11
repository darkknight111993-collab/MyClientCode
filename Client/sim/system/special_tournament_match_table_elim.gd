# @orig_class: CSpecialTournamentMatchTableElim
# @status: done
class_name SpecialTournamentMatchTableElim
extends UIDialog

var bracket_matches: Array[Dictionary] = []
var current_round: int = 0


# @orig_method: 0x0060BD6F CSpecialTournamentMatchTableElim::CSpecialTournamentMatchTableElim
func _init() -> void:
	super._init()
	bracket_matches = []
	current_round = 0


# @orig_method: 0x0060B86C CSpecialTournamentMatchTableElim::~CSpecialTournamentMatchTableElim
func close() -> void:
	bracket_matches.clear()
	super.close()


func add_match(team_a: String, team_b: String, winner: String = "") -> void:
	bracket_matches.append({"team_a": team_a, "team_b": team_b, "winner": winner})
