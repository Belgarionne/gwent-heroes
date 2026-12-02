@tool
extends GridContainer

signal cardSelected(index: int)

@export var deck: DeckData:
	get: return deck
	set(value):
		deck = value
		refresh()

@export var cardHeight: float = 150

@export var selectedIndex: int = 0:
	get: return selectedIndex
	set(value):
		selectedIndex = value
		refreshSelected()

var cardView: PackedScene = preload("res://scenes/views/CardView.tscn")

func refreshSelected() -> void:
	for child in get_children():
		child.selected = false
	
	if selectedIndex >= 0:
		var node: CardView = get_child(selectedIndex)
		node.selected = true

func refresh() -> void:
	if not is_node_ready(): await ready
	
	for child in get_children(): child.queue_free()
	
	if deck == null: return # Don't show any cards for a "null deck"
	
	for i in deck.cards.size():
		var node: CardView = cardView.instantiate()
		node.clicked.connect(func():
			cardSelected.emit(i)
		)
		
		node.custom_minimum_size.y = cardHeight
		node.custom_minimum_size.x = cardHeight * 0.7
		
		node.card = deck.cards[i]
		
		add_child(node)
