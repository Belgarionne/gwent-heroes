extends Control

@onready var playerHand = %PlayerHand
#@onready var cardView: PackedScene = preload("res://scenes/CardView.tscn")

signal playerStateChanged(state: PlayerState)
signal aiStateChanged(state: PlayerState)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Shouldn't happen if using normal scene flow, this is just for individual testing
	if (Globals.playerDeck == null):
		Globals.playerDeck = preload("res://resources/TestDeck.tres")
		Globals.aiDeck = preload("res://resources/TestDeck.tres")
	
	#for card in Globals.playerDeck.cards:
		#var newView: CardView = cardView.instantiate()
		#newView.card = 
	

#func drawCard(user: User):
	#pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
