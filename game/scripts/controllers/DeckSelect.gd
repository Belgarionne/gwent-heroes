extends Control

@export var decks: Array[DeckData]

@onready var deckList = %DeckList
@onready var cardGrid = %CardGrid
@onready var selectedCard: CardView = %SelectedCard
@onready var playButton: Button = %PlayButton
@onready var cardEffect: Label = %EffectLabel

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
	fillDescription(selectedCard.card)
	cardGrid.selectedIndex = index
	
	
func fillDescription(card: CardData) ->void:
	var description:String = ""
	if card!=null:
		if card.type==CardData.Type.WEATHER:
			if card.row==-1:
				description="Clears all weather"
			else:
				match card.row:
					CardData.Row.FRONT:
						description="Front "
					CardData.Row.MIDDLE:
						description="Middle "
					CardData.Row.BACK:
						description="Back "
				description+="row card strength becomes 1"
		for effect in card.effects:
			# Duplicates this card
			if effect == CardData.EFFECT.TWIN:
				description+="Card duplicates on play\n\n"
			if effect == CardData.EFFECT.RESURRECT:
				description+="Returns a random unit (not special or weather) from the discard pile to your hand\n\n"
			if effect == CardData.EFFECT.DRAW:
				description+="Draw a card\n\n"
			if effect==CardData.EFFECT.EXECUTE:
				description+="Destroys the strongest enemy unit\n\n"
			if effect==CardData.EFFECT.SNAP:
				description+="Clears the affected row on both sides of the battlefield\n\n"
	cardEffect.text=description
	return

func selectDeck(deck: DeckData) -> void:
	if !is_node_ready(): return
	
	Globals.playerDeck = deck
	cardGrid.deck = deck
	selectCard(-1)
