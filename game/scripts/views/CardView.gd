@tool
class_name CardView extends Control

signal clicked(card: CardData)

@export var card: CardData:
	get: return card
	set(value):
		card = value
		updateDetails()

@onready var nameLbl: Label = %NameLabel
@onready var strLbl: Label = %StrengthLabel
@onready var typeLbl: Label = %TypeLabel
@onready var art: TextureRect = %Art

var nameFontRatio: float;
var strFontRatio: float;
var typeFontRatio: float;

var initialHeight: float = 150.0;

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		clicked.emit(card)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	custom_minimum_size = Vector2(custom_minimum_size.y * 0.7, custom_minimum_size.y)
	
	nameFontRatio = nameLbl.get_theme_font_size("font_size") / initialHeight
	strFontRatio = nameLbl.get_theme_font_size("font_size") / initialHeight
	typeFontRatio = nameLbl.get_theme_font_size("font_size") / initialHeight
	
	#updateDetails()
	updateFonts()

func updateFonts():
	if not is_node_ready(): await ready
	
	var height = size.y
	if height <= 0: return
	
	setFontSize(strLbl, height * strFontRatio)
	setFontSize(typeLbl, height * typeFontRatio)
	setFontSize(nameLbl, height * nameFontRatio)

func setFontSize(label: Label, fontSize: float):
	label.add_theme_font_size_override("font_size", max(1, roundi(fontSize)))

func updateDetails():
	if not is_node_ready(): await ready
	
	if card == null:
		visible = false
		return
	else:
		visible = true
	
	nameLbl.text = card.name
	art.texture = card.image
	
	if (card.type == CardData.Type.UNIT):
		strLbl.visible = true
		strLbl.text = str(card.strength)
		typeLbl.text = "Unit"
	elif (card.type == CardData.Type.WEATHER):
		strLbl.visible = false
		typeLbl.text = "Weather"
	else:
		strLbl.visible = false
		typeLbl.text = "UNDEFINED"
