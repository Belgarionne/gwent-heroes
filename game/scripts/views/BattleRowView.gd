@tool
class_name BattleRowView extends Control

signal rowSelected(row: int)

@export var rowIndex: int = 0

@export var totalStrength: int = 0:
	get: return totalStrength
	set(value):
		totalStrength = value
		updateStrength()

@export var units: Array[CardData]:
	get: return units
	set(value):
		units = value
		updateUnits()

@onready var unitBox: HBoxContainer = %UnitBox
@onready var strengthLbl: Label = %TotalStrength

var unitView: PackedScene = preload("res://scenes/views/UnitView.tscn")

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		rowSelected.emit(rowIndex)

func updateStrength() -> void:
	if not is_node_ready(): await ready
	strengthLbl.text = str(totalStrength)

func updateUnits() -> void:
	if not is_node_ready(): await ready
	print("Updating units...")
	# Clear the current units
	for child in unitBox.get_children():
		child.queue_free()
	
	for unit in units:
		var newUnit = unitView.instantiate()
		newUnit.unit = unit
		unitBox.add_child(newUnit)

func refresh(state: PlayerState) -> void:
	totalStrength = state.rowStrengths[rowIndex]
	units.assign(state.battlefieldRows[rowIndex])
	updateUnits()
