class_name Unit
extends RefCounted

@export var baseCard: UnitCard = null
@export var strength: int = 0

func _init(card: UnitCard):
	self.baseCard = card
	self.strength = card.strength
