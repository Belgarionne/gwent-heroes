@tool
extends Control

@onready var fill: Control = %Fill

@export var filled: bool = true:
	get: return filled
	set(value):
		filled = value
		if is_node_ready(): fill.visible = value

func _ready() -> void:
	fill.visible = filled
