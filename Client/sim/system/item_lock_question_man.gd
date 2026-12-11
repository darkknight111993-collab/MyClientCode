# @orig_class: CItemLockQuestionMan
# @status: done
class_name ItemLockQuestionMan
extends RefCounted

var questions: Dictionary = {}


# @orig_method: 0x00986C73 CItemLockQuestionMan::CItemLockQuestionMan
func _init() -> void:
	questions = {}


# @orig_method: 0x00986D11 CItemLockQuestionMan::~CItemLockQuestionMan
func dispose() -> void:
	questions.clear()


func register_question(question_id: int, prompt: String) -> void:
	questions[question_id] = prompt


func get_question(question_id: int) -> String:
	return String(questions.get(question_id, ""))
