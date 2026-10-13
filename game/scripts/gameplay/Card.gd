class_name Card
extends Resource

@export var name: String = "Card"
@export var description: String = "Description of this card goes here"
@export var image: Texture2D = null

# Returns if the card was successfully played or not
func Play(user: User) -> bool:
	print("%s played card: %s!" % [user.name, name])
	return true
