extends Control

@export var decks: Array[DeckData]

@onready var deckList: ItemList = %DeckList
@onready var cardGrid: GridContainer = %CardGrid
@onready var selectedCard: CardView = %SelectedCard

func playMatch() -> void:
	get_tree().change_scene_to_file("res://scenes/Match.tscn")

func _ready() -> void:
	# Give the AI a random deck
	Globals.aiDeck = decks[randi_range(0, decks.size() - 1)]
	
	deckList.item_selected.connect(func(index: int): selectDeck(decks[index]))
	
	for card: CardView in cardGrid.get_children():
		card.gui_input.connect(
			func(event: InputEvent):
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					selectCard(card.card)
		)
	
	deckList.clear()
	for deck in decks:
		deckList.add_item(deck.name)
	
	deckList.select(0)
	selectDeck(decks[0])
	selectCard(decks[0].cards[0])
	

func selectCard(card: CardData):
	selectedCard.card = card

func selectDeck(deck: DeckData) -> void:
	if !is_node_ready(): return
	
	Globals.playerDeck = deck
	
	for i in range(0, 30):
		if i < deck.cards.size():
			cardGrid.get_child(i).card = deck.cards[i]
		else:
			cardGrid.get_child(i).card = null
	
	selectCard(deck.cards[0])
