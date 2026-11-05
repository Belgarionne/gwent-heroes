@tool
extends Control

signal cardSelected(index: int)

var cardView: PackedScene = preload("res://scenes/views/CardView.tscn")

@export var cardHeight: float = 150

@export var cards: Array[CardData]:
	get: return cards
	set(value):
		cards = value
		updateHand()

func updateHand() -> void:
	if not is_node_ready(): await ready
	
	for child in get_children(): child.queue_free()
	
	for i in cards.size():
		if cards[i] == null: continue
		
		var node: CardView = cardView.instantiate()
		node.card = cards[i]
		node.custom_minimum_size.y = cardHeight
		node.custom_minimum_size.x = cardHeight * 0.7
		
		node.clicked.connect(func(data): cardSelected.emit(i))
		
		add_child(node)

func refresh(state: PlayerState) -> void:
	cards = state.hand
