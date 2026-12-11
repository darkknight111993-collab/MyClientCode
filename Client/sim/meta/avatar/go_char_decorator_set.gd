# @orig_class: CGOCharDecoratorSet
# @status: done
class_name GOCharDecoratorSet
extends GameObject

var decorators: Array[GOCharDecorator] = []


# @orig_method: 0x0041BDB8 CGOCharDecoratorSet::CGOCharDecoratorSet
func _init() -> void:
	decorators = []
	set_valid(true)


func add_decorator(deco: GOCharDecorator) -> void:
	if deco != null:
		decorators.append(deco)


func update_for_bomber(bomber: GOBomber) -> void:
	for d: GOCharDecorator in decorators:
		if d is GOCharDecoratorFollower:
			(d as GOCharDecoratorFollower).follow_bomber(bomber)
		else:
			d.attach_to_bomber(bomber)
