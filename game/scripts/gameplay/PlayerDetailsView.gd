@tool
extends Control

@onready var nameLbl: Label = %Name
@onready var strengthLbl: Label = %Strength

@onready var roundCount: HBoxContainer = %RoundCount

@export var label: String = "Name":
	get: return label
	set(value):
		label = value
		if is_node_ready(): nameLbl.text = value

@export var strength: int = 0:
	get: return strength
	set(value):
		strength = value
		if is_node_ready(): strengthLbl.text = str(value)

@export var wins: int = 0:
	get: return wins
	set(value):
		wins = value
		if is_node_ready(): updateWins(value)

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
