extends Node

func exitGame() -> void:
	get_tree().quit();

func selectDeck() -> void:
	get_tree().change_scene_to_file("res://scenes/DeckSelection.tscn")
