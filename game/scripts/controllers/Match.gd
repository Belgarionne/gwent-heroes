extends Control

@onready var playerHand: CardHandView = %PlayerHand
@onready var playerDetails: PlayerDetailsView = %PlayerDetails
@onready var playerDrawPile: CardPileView = %PlayerDrawPile
@onready var playerDiscardPile: CardPileView = %PlayerDiscardPile

@onready var aiHand: CardHandView = %AIHand
@onready var aiDetails: PlayerDetailsView = %AIDetails
@onready var aiDrawPile: CardPileView = %AIDrawPile
@onready var aiDiscardPile: CardPileView = %AIDiscardPile

@onready var selectedCard: CardView = %SelectedCard
@onready var weatherCard: CardView = %Weather

@onready var passButton: Button = %PassButton

var aiRows: Array[BattleRowView]
var playerRows: Array[BattleRowView]

var state: MatchState = null

var selectedCardIndex = -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Shouldn't happen if using normal scene flow, this is just for individual testing
	if (Globals.playerDeck == null):
		Globals.playerDeck = preload("res://resources/TestDeck.tres")
		Globals.aiDeck = preload("res://resources/TestDeck.tres")
	
	state = MatchState.new(Globals.playerDeck, Globals.aiDeck)
	
	aiRows = [
		%AIRows.get_child(0) as BattleRowView,
		%AIRows.get_child(1) as BattleRowView,
		%AIRows.get_child(2) as BattleRowView
	]
	
	playerRows = [
		%PlayerRows.get_child(0) as BattleRowView,
		%PlayerRows.get_child(1) as BattleRowView,
		%PlayerRows.get_child(2) as BattleRowView
	]
	
	state.player.drawCards(10)
	state.ai.drawCards(10)
	
	afterAction()

func _input(event: InputEvent) -> void:
	# ToDo: Make sure it is the player's turn
	if event is InputEventMouseButton and event.pressed:
		var clickedIndex = playerHand.getCardIndexAt(event.global_position)
		if clickedIndex >= 0 and clickedIndex == selectedCardIndex:
			print("Play Card")
			playCard(state.player, selectedCardIndex)
		else:
			selectCard(0, clickedIndex)

func selectCard(playerIndex: int, cardIndex: int) -> void:
	if playerIndex == 0:
		playerHand.selectedIndex = cardIndex
		selectedCardIndex = cardIndex
		selectedCard.card = state.player.hand[selectedCardIndex] if selectedCardIndex >= 0  else null
	else:
		aiHand.selectedIndex = cardIndex

func deselectCard(playerIndex: int) -> void:
	selectCard(playerIndex, -1)

func playCard(player: PlayerState, cardIndex: int) -> void:
	state.playCard(player, cardIndex)
	
	# Deselect both players cards
	deselectCard(0)
	deselectCard(1)
	
	afterAction()
	
	# ToDo: Alternate turns here

func afterAction() -> void:
	refreshViews()

func refreshViews() -> void:
	weatherCard.card = state.weather
	
	# Player
	playerHand.cards = state.player.hand
	playerDetails.wins = state.player.wins
	playerDetails.strength = state.getTotalStrength(state.player)
	playerDetails.passed = state.player.passed
	playerDrawPile.count = state.player.drawPile.size()
	playerDiscardPile.count = 0 # ToDo: Add discard pile
	
	# AI
	aiHand.cards = state.ai.hand
	aiDetails.wins = state.ai.wins
	aiDetails.strength = state.getTotalStrength(state.ai)
	aiDetails.passed = state.ai.passed
	aiDrawPile.count = state.ai.drawPile.size()
	aiDiscardPile.count = 0 # ToDo: Add discard pile
	
	# Battlefield
	for i in 3:
		var playerRow: int = playerRows[i].rowIndex
		playerRows[i].totalStrength = state.getRowStrength(state.player, playerRow)
		playerRows[i].units = state.player.getRow(playerRow)
		
		var aiRow: int = aiRows[i].rowIndex
		aiRows[i].totalStrength = state.getRowStrength(state.ai, aiRow)
		aiRows[i].units = state.ai.getRow(aiRow)
