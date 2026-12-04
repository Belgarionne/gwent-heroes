@tool
class_name BattleRowView extends Control

signal unitSelected(unit: UnitState)

@export var highlighted: bool = false:
	get: return highlighted
	set(value):
		highlighted = value
		refreshHighlight()

@export var rowIndex: int = 0

@export var totalStrength: int = 0:
	get: return totalStrength
	set(value):
		totalStrength = value
		refreshStrength()

var units: Array[UnitState]:
	get: return units
	set(value):
		units = value
		refreshUnits()

@onready var unitBox: HBoxContainer = %UnitBox
@onready var strengthLbl: Label = %TotalStrength
@onready var overlay: Panel = %Overlay

var unitView: PackedScene = preload("res://scenes/views/UnitView.tscn")

func refreshHighlight() -> void:
	if not is_node_ready(): await ready
	
	overlay.visible = highlighted

func refreshStrength() -> void:
	if not is_node_ready(): await ready
	strengthLbl.text = str(totalStrength)

func refreshUnits() -> void:
	if not is_node_ready(): await ready
	
	# Clear the current units
	for child in unitBox.get_children():
		child.queue_free()
	
	for unit in units:
		var newUnit: UnitView = unitView.instantiate()
		newUnit.unit = unit
		newUnit.clicked.connect(func(): unitSelected.emit(unit))
		unitBox.add_child(newUnit)
