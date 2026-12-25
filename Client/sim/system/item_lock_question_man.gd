# @orig_class: CItemLockQuestionMan
# @c_ref: code_0577.c sub_986C73 (TSingleton<CItemLockQuestionMan> dword_E63FBC; string 0xC85060 "questionstr.ssd")
# TODO_VERIFY: questionstr.ssd is MISSING_ASSET in assets_compact.txt; stub keeps Dictionary questions
# @status: done
class_name ItemLockQuestionMan
extends RefCounted

const SSD_QUESTION_STR: String = "questionstr.ssd"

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
