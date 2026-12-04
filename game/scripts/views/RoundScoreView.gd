@tool
class_name RoundScoreView extends Node

@onready var playerLbl: Label = %Score1
@onready var aiLbl: Label = %Score2

@export var scores: Array[int] = [0, 0]:
	get: return scores
	set(value):
		scores = value
		refreshScores()

@export var playerScore: int = 0:
	get: return scores[0]
	set(value):
		scores = [value, scores[1]]

@export var aiScore: int = 0:
	get: return scores[1]
	set(value):
		scores = [scores[0], value]

func refreshScores() -> void:
	if not is_node_ready(): await ready
	
	if scores.size() != 2:
		printerr("Cannot display invalid scores. Size needs to be 2 (player and ai).")
		return
	
	# Hand size win
	playerLbl.text = str(scores[0])
	aiLbl.text = str(scores[1])
	
	# Colors
	if scores[0] > scores[1]:
		playerLbl.modulate = Color.GREEN
		aiLbl.modulate = Color.RED
	elif scores[1] > scores[0]:
		aiLbl.modulate = Color.GREEN
		playerLbl.modulate = Color.RED
	else:
		playerLbl.modulate = Color.LIGHT_GRAY
		aiLbl.modulate = Color.LIGHT_GRAY
