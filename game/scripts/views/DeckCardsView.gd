@tool
extends GridContainer

signal cardSelected(card: CardData)

@export var deck: DeckData:
	get: return deck
	set(value):
		deck = value
		refresh()

@export var cardHeight: float = 150

var cardView: PackedScene = preload("res://scenes/views/CardView.tscn")

func refresh():
	if not is_node_ready(): await ready
	
	for child in get_children(): child.queue_free()
	
	if deck == null: return # Don't show any cards for a "null deck"
	
	for card in deck.cards:
		var node: CardView = cardView.instantiate()
		node.clicked.connect(cardSelected.emit)
		
		node.custom_minimum_size.y = cardHeight
		node.custom_minimum_size.x = cardHeight * 0.7
		
		node.card = card
		
		add_child(node)
