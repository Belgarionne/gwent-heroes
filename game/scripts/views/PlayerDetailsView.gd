@tool
extends Control

@onready var nameLbl: Label = %Name
@onready var strengthLbl: Label = %Strength

@onready var roundCount: HBoxContainer = %RoundCount

@export var label: String = "Name":
	get: return label
	set(value):
		label = value
		updateName()

@export var strength: int = 0:
	get: return strength
	set(value):
		strength = value
		updateStrength()

@export var wins: int = 0:
	get: return wins
	set(value):
		wins = value
		if is_node_ready(): updateWins(value)

func updateName() -> void:
	if not is_node_ready(): await ready
	nameLbl.text = label

func updateStrength() -> void:
	if not is_node_ready(): await ready
	strengthLbl.text = str(strength)

func updateWins(count: int) -> void:
	var i: int = 0
	for child in roundCount.get_children():
		child.filled = i < count
		i += 1

func _ready() -> void:
	nameLbl.text = label
	strengthLbl.text = str(strength)
	updateWins(wins)

func refresh(state: PlayerState):
	label = state.name
	strength = state.totalStrength
	wins = state.wins
