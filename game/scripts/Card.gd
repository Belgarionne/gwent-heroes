class_name Card
extends Resource

@export var name: String = "Card"
@export var description: String = "Description of this card goes here"
@export var image: Texture2D = null

# ToDo: Add card play logic here
func Play():
	print("Played card: %s!" % [name])
