@tool
class_name EffectIconView extends Control

@export var effect: CardData.EFFECT:
	get: return effect
	set(value):
		effect = value
		refreshIcon()

@onready var twinIcon: Control = %TwinIcon
@onready var resurrectIcon: Control = %ResurrectIcon
@onready var drawIcon: Control = %DrawIcon
@onready var exeuteIcon: Control = %ExecuteIcon
@onready var snapIcon: Control = %SnapIcon

func refreshIcon() -> void:
	if not is_node_ready(): await ready
	
	twinIcon.visible = effect == CardData.EFFECT.TWIN
	resurrectIcon.visible = effect == CardData.EFFECT.RESURRECT
	drawIcon.visible = effect == CardData.EFFECT.DRAW
	exeuteIcon.visible = effect == CardData.EFFECT.EXECUTE
	snapIcon.visible = effect == CardData.EFFECT.SNAP
