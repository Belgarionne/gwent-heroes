@tool
class_name CardHandView extends Control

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

@export var cards: Array[CardData]:
	get: return cards
	set(value):
		cards = value
		refresh()

func getCardIndexAt(pos: Vector2) -> int:
	# Check selected card first because it covers others
	if selectedIndex >= 0 and get_child(selectedIndex).get_global_rect().has_point(pos):
		return selectedIndex
	
	for i in range(get_child_count() - 1, -1, -1):
		if get_child(i).get_global_rect().has_point(pos):
			return i
		# Optional check algorithm if rotation is added later
		#var local: Vector2 = get_child(i).get_global_transform().affine_inverse() * pos
		#if Rect2(Vector2.ZERO, get_child(i).size).has_point(local):
			#return i
	return -1

func refreshSelected():
	for i in get_child_count():
		var child: CardView = get_child(i)
		child.selected = false
	
	if selectedIndex >= 0:
		var selectedCard: CardView = get_child(selectedIndex)
		selectedCard.selected = true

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
		
		add_child(node)
