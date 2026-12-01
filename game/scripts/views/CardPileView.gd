@tool
class_name CardPileView extends Control

@export var count: int = 0:
	get: return count
	set(value):
		count = value
		refresh()

@onready var countLbl: Label = %Count

func refresh() -> void:
	if not is_node_ready(): await ready
	countLbl.text = str(count)
