@tool
extends ItemList

signal deckSelected(deck: DeckData)

@export var decks: Array[DeckData]:
	get: return decks
	set(value):
		decks = value
		updateDecks()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	item_selected.connect(func(index): deckSelected.emit(decks[index]))

func updateDecks() -> void:
	if not is_node_ready(): await ready
	
	clear()
	for deck in decks:
		if deck != null: add_item(deck.name)
	
	select(0)
