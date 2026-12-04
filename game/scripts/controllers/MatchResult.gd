extends Control

@onready var roundsContainer: VBoxContainer = %Rounds
@onready var titleLabel: Label = %TitleLabel

var roundViews: Array[RoundScoreView] = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in roundsContainer.get_children():
		roundViews.append(child)
	
	var playerWins: int = 0
	var aiWins: int = 0
	
	for i in Globals.matchRecords.size():
		var playerScore = Globals.matchRecords[i][0]
		var aiScore = Globals.matchRecords[i][1]
		
		roundViews[i].playerScore = playerScore
		roundViews[i].aiScore = aiScore
		
		if playerScore > aiScore: playerWins += 1
		elif aiScore > playerScore: aiWins += 1
	
	# Don't show all 3 rounds if there were only 2 (won twice in a row)
	for i in 3 - Globals.matchRecords.size():
		roundViews[2 - i].visible = false
	
	if playerWins > aiWins: titleLabel.text = "VICTORY!"
	elif aiWins > playerWins: titleLabel.text = "DEFEAT..."
	else: titleLabel.text = "DRAW"

func returnToMainMenu() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func rematch() -> void:
	get_tree().change_scene_to_file("res://scenes/Match.tscn")
