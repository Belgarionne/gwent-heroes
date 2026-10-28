class_name CardView
extends Control

@export var card: Card:
	get: return card
	set(value):
		card = value
		if is_node_ready(): updateDetails()

@onready var nameLbl: Label = %NameLabel
@onready var strLbl: Label = %StrengthLabel
@onready var typeLbl: Label = %TypeLabel

var nameFontRatio: float;
var strFontRatio: float;
var typeFontRatio: float;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	custom_minimum_size = Vector2(custom_minimum_size.y * 0.7, custom_minimum_size.y)
	
	nameFontRatio = nameLbl.get_theme_font_size("font_size") / 100.0
	strFontRatio = nameLbl.get_theme_font_size("font_size") / 100.0
	typeFontRatio = nameLbl.get_theme_font_size("font_size") / 100.0
	
	#updateDetails()
	updateFonts()

func updateFonts():
	if !is_node_ready(): return
	
	var height = size.y
	if height <= 0: return
	
	setFontSize(strLbl, height * strFontRatio)
	setFontSize(typeLbl, height * typeFontRatio)
	setFontSize(nameLbl, height * nameFontRatio)

func setFontSize(label: Label, fontSize: float):
	label.add_theme_font_size_override("font_size", max(1, roundi(fontSize)))

func updateDetails():
	if !is_node_ready(): return
	
	if card == null:
		visible = false
		return
	else:
		visible = true
	
	nameLbl.text = card.name
	
	if (card is UnitCard):
		strLbl.visible = true
		strLbl.text = str((card as UnitCard).strength)
		typeLbl.text = "Unit"
	elif (card is SpecialCard):
		strLbl.visible = false
		typeLbl.text = "Special"
	elif (card is WeatherCard):
		strLbl.visible = false
		typeLbl.text = "Weather"
	else:
		strLbl.visible = false
		typeLbl.text = "UNDEFINED"
