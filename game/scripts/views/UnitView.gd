@tool
extends Control

var unit: UnitState:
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
	
	if unit.data.type != CardData.Type.UNIT:
		print("UnitView displaying non-unit card: " + unit.data.name)
		strengthLbl.text = "0"
	else:
		# Color differently if it is lower or higher strength than normal
		# Shows buffs and debuffs
		var color = Color.WHITE
		if unit.strength < unit.data.strength: color = Color.RED
		elif unit.strength > unit.data.strength: color = Color.GREEN
		
		strengthLbl.text = str(unit.strength)
		strengthLbl.modulate = color
		art.texture = unit.data.image
