@tool
class_name BattleRowView extends Control

signal clicked(row: int)

@export var rowIndex: int = 0

@export var totalStrength: int = 0:
	get: return totalStrength
	set(value):
		totalStrength = value
		refreshStrength()

@export var units: Array[CardData]:
	get: return units
	set(value):
		units = value
		refreshUnits()

@onready var unitBox: HBoxContainer = %UnitBox
@onready var strengthLbl: Label = %TotalStrength

var unitView: PackedScene = preload("res://scenes/views/UnitView.tscn")

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		clicked.emit(rowIndex)

func refreshStrength() -> void:
	if not is_node_ready(): await ready
	strengthLbl.text = str(totalStrength)

func refreshUnits() -> void:
	if not is_node_ready(): await ready
	
	# Clear the current units
	for child in unitBox.get_children():
		child.queue_free()
	
	for unit in units:
		var newUnit = unitView.instantiate()
		newUnit.unit = unit
		unitBox.add_child(newUnit)
