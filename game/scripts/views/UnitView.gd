@tool
extends Control

@export var data: CardData:
	get: return data
	set(value):
		data = value
		refresh()

@onready var art: TextureRect = %Art
@onready var strengthLbl: Label = %Strength

func refresh() -> void:
	if not is_node_ready(): await ready
	
	if data == null:
		art.visible = false
		strengthLbl.visible = false
		return
	
	if data.type != CardData.Type.UNIT:
		print("UnitView displaying non-unit card: " + data.name)
		
		strengthLbl.text = "0"
		
	else:
		strengthLbl.text = str(data.strength)
		art.texture = data.image
