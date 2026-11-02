extends Node

func exitGame() -> void:
	get_tree().quit();

func selectDeck() -> void:
	print("Changing scene...")
	get_tree().change_scene_to_file("res://scenes/DeckSelection.tscn")
