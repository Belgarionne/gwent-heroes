class_name UnitState extends RefCounted

var data: CardData
var strength: int = 0
var isTwin = false

func _init(card: CardData) -> void:
	self.data = card.duplicate()
	self.strength = card.strength
	self.isTwin = false

func reset() -> void:
	strength = data.strength

func clone() -> UnitState:
	var copy = UnitState.new(data)
	copy.strength = strength
	copy.isTwin = isTwin
	return copy
