@tool
extends Control

@export var unit: CardData:
	get: return unit
	set(value):
		unit = value
		refresh()

@onready var art: TextureRect = %Art
@onready var strengthLbl: Label = %Strength

func refresh() -> void:
	if not is_node_ready(): await ready
	
	if unit == null:
		art.visible = false
		strengthLbl.visible = false
		return
	
	if unit.type != CardData.Type.UNIT:
		print("UnitView displaying non-unit card: " + unit.name)
		strengthLbl.text = "0"
	else:
		strengthLbl.text = str(unit.strength)
		art.texture = unit.image
