@tool
class_name PlayerDetailsView extends Control

@onready var nameLbl: Label = %Name
@onready var strengthLbl: Label = %Strength
@onready var roundCount: HBoxContainer = %RoundCount
@onready var passLabel: Label = %PassLabel

@export var label: String = "Name":
	get: return label
	set(value):
		label = value
		refreshName()

@export var strength: int = 0:
	get: return strength
	set(value):
		strength = value
		refreshStrength()

@export var wins: int = 0:
	get: return wins
	set(value):
		wins = value
		refreshWins(value)

@export var passed: bool = false:
	get: return passed
	set(value):
		passed = value
		refreshPassed()

func refreshName() -> void:
	if not is_node_ready(): await ready
	nameLbl.text = label

func refreshStrength() -> void:
	if not is_node_ready(): await ready
	strengthLbl.text = str(strength)

func refreshWins(count: int) -> void:
	if not is_node_ready(): await ready
	var i: int = 0
	for child in roundCount.get_children():
		child.filled = i < count
		i += 1

func refreshPassed() -> void:
	if not is_node_ready(): await ready
	passLabel.visible = passed
