@tool
class_name CardHandView extends Control

signal cardSelected(index: int)
signal cardDoubleSelected(index: int)

var cardView: PackedScene = preload("res://scenes/views/CardView.tscn")

@export var cardHeight: float = 150:
	get: return cardHeight
	set(value):
		cardHeight = value
		refresh()

@export var selectedIndex: int = -1:
	get: return selectedIndex
	set(value):
		selectedIndex = value
		refreshSelected()

@export var flipped: bool = false:
	get: return flipped
	set(value):
		flipped = value
		refresh()

@export var active: bool = true:
	get: return active
	set(value):
		active = value
		refreshOffset()

@export var cards: Array[CardData]:
	get: return cards
	set(value):
		cards = value
		refresh()

func refreshSelected():
	if not is_node_ready(): await ready
	
	for i in get_child_count():
		var child: CardView = get_child(i)
		child.selected = false
	
	if selectedIndex >= 0:
		var selectedCard: CardView = get_child(selectedIndex)
		selectedCard.selected = true

func refreshOffset() -> void:
	if not is_node_ready(): await ready
	
	offset_transform_enabled = !active
	
	if !active: selectedIndex = -1

func refresh() -> void:
	if not is_node_ready(): await ready
	
	for child in get_children(): child.queue_free()
	
	for i in cards.size():
		if cards[i] == null: continue
		
		var node: CardView = cardView.instantiate()
		node.card = cards[i]
		node.flipped = flipped
		node.custom_minimum_size.y = cardHeight
		node.custom_minimum_size.x = cardHeight * 0.7
		
		node.offset_transform_position.y *= sign(offset_transform_position.y)
		
		node.clicked.connect(func(): cardClicked(i))
		
		if i == selectedIndex:
			node.selected = true
		
		add_child(node)

func cardClicked(index: int) -> void:
	if !active: return
	
	if index == selectedIndex:
		cardDoubleSelected.emit(index)
	else:
		cardSelected.emit(index)
