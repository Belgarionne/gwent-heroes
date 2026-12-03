class_name UnitState extends RefCounted

var data: CardData
var strength: int = 0

func _init(card: CardData) -> void:
	self.data = card.duplicate()
	self.strength = card.strength

func reset() -> void:
	strength = data.strength

func clone() -> UnitState:
	var copy = UnitState.new(data)
	copy.strength = strength
	return copy
