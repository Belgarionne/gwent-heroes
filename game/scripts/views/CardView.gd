@tool
class_name CardView extends Control

signal clicked()

@export var card: CardData:
	get: return card
	set(value):
		card = value
		refresh()

# Whether the card is flipped to not show details or not (back facing up)
@export var flipped: bool = false:
	get: return flipped
	set(value):
		flipped = value
		refresh()

@export var selected: bool = false:
	get: return selected
	set(value):
		selected = value
		refresh()

@onready var nameLbl: Label = %NameLabel
@onready var strLbl: Label = %StrengthLabel
@onready var typeLbl: Label = %TypeLabel
@onready var art: TextureRect = %Art

@onready var frontRoot: Control = %Front
@onready var backRoot: Control = %Back
@onready var effectBox: HBoxContainer = %EffectIcons

var nameFontRatio: float;
var strFontRatio: float;
var typeFontRatio: float;

var initialHeight: float = 150.0;

var effectIconView: PackedScene = preload("res://scenes/views/EffectIconView.tscn")

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		clicked.emit()
		accept_event()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	custom_minimum_size = Vector2(custom_minimum_size.y * 0.7, custom_minimum_size.y)
	
	nameFontRatio = nameLbl.get_theme_font_size("font_size") / initialHeight
	strFontRatio = nameLbl.get_theme_font_size("font_size") / initialHeight
	typeFontRatio = nameLbl.get_theme_font_size("font_size") / initialHeight
	
	#updateDetails()
	scaleFonts()

func scaleFonts() -> void:
	if not is_node_ready(): await ready
	
	var height = size.y
	if height <= 0: return
	
	setFontSize(strLbl, height * strFontRatio)
	setFontSize(typeLbl, height * typeFontRatio)
	setFontSize(nameLbl, height * nameFontRatio)

func setFontSize(label: Label, fontSize: float) -> void:
	label.add_theme_font_size_override("font_size", max(1, roundi(fontSize)))

func refresh() -> void:
	if not is_node_ready(): await ready
	
	if selected:
		scale.x = 1.25
		scale.y = 1.25
		offset_transform_enabled = true
		z_index = 1
	else:
		scale.x = 1.0
		scale.y = 1.0
		offset_transform_enabled = false
		z_index = 0
	
	if flipped or card == null:
		frontRoot.visible = false
		backRoot.visible = true
		return
	else:
		frontRoot.visible = true
		backRoot.visible = false
	
	nameLbl.text = card.name
	art.texture = card.image
	
	if (card.type == CardData.Type.UNIT):
		strLbl.visible = true
		strLbl.text = str(card.strength)
		
		if card.row == 0:
			typeLbl.text = "Brawler"
		elif card.row == 1:
			typeLbl.text = "Marksman"
		elif card.row == 2:
			typeLbl.text = "Tactician"
		
	elif (card.type == CardData.Type.WEATHER):
		strLbl.visible = false
		typeLbl.text = "Weather"
	elif (card.type == CardData.Type.SPECIAL):
		strLbl.visible = false
		typeLbl.text = "Special"
	else:
		strLbl.visible = false
		typeLbl.text = "UNDEFINED"
	
	for child in effectBox.get_children(): child.queue_free()
	
	for effect in card.effects:
		var node: EffectIconView = effectIconView.instantiate()
		node.effect = effect
		effectBox.add_child(node)
