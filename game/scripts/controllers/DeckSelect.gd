extends Control

@export var decks: Array[DeckData]

@onready var deckList = %DeckList
@onready var cardGrid = %CardGrid
@onready var selectedCard: CardView = %SelectedCard
@onready var playButton: Button = %PlayButton

func _ready() -> void:
	# Give the AI a random deck
	Globals.aiDeck = decks[randi_range(0, decks.size() - 1)]
	
	playButton.pressed.connect(playMatch)
	
	deckList.decks = decks
	deckList.item_selected.connect(func(index: int): selectDeck(decks[index]))
	cardGrid.cardSelected.connect(selectCard)
	
	selectDeck(decks[0])

func playMatch() -> void:
	get_tree().change_scene_to_file("res://scenes/Match.tscn")

func selectCard(index: int) -> void:
	selectedCard.card = Globals.playerDeck.cards[index] if index >= 0 else null
	cardGrid.selectedIndex = index

func selectDeck(deck: DeckData) -> void:
	if !is_node_ready(): return
	
	Globals.playerDeck = deck
	cardGrid.deck = deck
	selectCard(-1)
