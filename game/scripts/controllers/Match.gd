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
var aiBrain: AIBrain = null

var selectedCardIndex = -1

var currentTurn: int = -1 # 0 = Player, 1 = AI, -1 = Neither

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Shouldn't happen if using normal scene flow, this is just for individual testing
	if (Globals.playerDeck == null):
		Globals.playerDeck = preload("res://resources/decks/Deck1-DC.tres")
		Globals.aiDeck = preload("res://resources/decks/Deck1-DC.tres")
	
	state = MatchState.new(Globals.playerDeck, Globals.aiDeck)
	aiBrain = AIBrain.new() # Default AI
	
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
	
	passButton.pressed.connect(func(): passRound(state.player))
	playerHand.cardSelected.connect(func(index: int): selectCard(0, index))
	playerHand.cardDoubleSelected.connect(func(index: int): playCard(state.player, index))
	
	passButton.disabled = true
	selectedCard.card = null
	
	refreshViews()
	
	# Small animation for drawing cards
	for i in 10:
		state.player.drawCards(1)
		state.ai.drawCards(1)
		refreshViews()
		await get_tree().create_timer(0.5).timeout
	
	await get_tree().create_timer(0.5).timeout
	
	currentTurn = randi_range(0, 1)
	
	afterAction()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		deselectCard(0)

func selectCard(playerIndex: int, cardIndex: int) -> void:
	if playerIndex == 0 and currentTurn == 0:
		playerHand.selectedIndex = cardIndex
		selectedCard.card = state.player.hand[cardIndex] if cardIndex >= 0 else null
	elif playerIndex == 1 and currentTurn == 1:
		aiHand.selectedIndex = cardIndex

func deselectCard(playerIndex: int) -> void:
	selectCard(playerIndex, -1)

func playCard(player: PlayerState, cardIndex: int) -> void:
	state.playCard(player, cardIndex)
	afterAction()

func passRound(player: PlayerState) -> void:
	player.passed = true
	afterAction()

func afterAction() -> void:
	refreshViews()
	
	currentTurn = (currentTurn + 1) % 2 # Alternate between 0 and 1
	
	# Repeat turns if someone has passed until both have passed
	if currentTurn == 0 and state.player.passed: currentTurn = 1
	elif currentTurn == 1 and state.ai.passed: currentTurn = 0
	
	var playerActive: bool = !state.player.passed and currentTurn == 0
	var aiActive: bool = !state.ai.passed and currentTurn == 1
	
	# Deselect both players cards
	deselectCard(0)
	deselectCard(1)
	
	passButton.disabled = !playerActive
	playerHand.active = playerActive
	aiHand.active = aiActive
	selectedCard.card = null
	
	refreshViews()
	await get_tree().process_frame
	
	if state.isRoundOver():
		currentTurn = -1 # Neither player's turn
		print("End round")
		return
	
	if currentTurn == 1:
		processAITurn()

# UI effects to go on top of picking the ai action
func processAITurn(playerIndex: int = 1) -> void:
	# Fake reaction time
	await get_tree().create_timer(0.5).timeout
	
	# Fake card selection to make it look like the ai is thinking about its decision
	var me: PlayerState = state.getPlayer(playerIndex)
	if !me.hand.is_empty():
		var cardDecisionCount = randi_range(0, int(me.hand.size() * 0.5))
		for i in cardDecisionCount:
			selectCard(playerIndex, randi_range(0, me.hand.size() - 1))
			await get_tree().create_timer(randf_range(0.5, 2)).timeout
	
	# Now find the actual card it will play
	var action = aiBrain.getAction(state, playerIndex)
	
	if action == -1:
		await get_tree().create_timer(randf_range(1, 2)).timeout
		passRound(me)
	else:
		selectCard(playerIndex, action)
		await get_tree().create_timer(randf_range(1, 2)).timeout
		playCard(me, action)

func refreshViews() -> void:
	weatherCard.card = state.weather
	
	# Player
	playerHand.cards = state.player.hand
	playerDetails.wins = state.player.wins
	playerDetails.strength = state.getTotalStrength(state.player)
	playerDetails.passed = state.player.passed
	playerDrawPile.count = state.player.drawPile.size()
	playerDiscardPile.count = state.player.discardPile.size()
	
	# AI
	aiHand.cards = state.ai.hand
	aiDetails.wins = state.ai.wins
	aiDetails.strength = state.getTotalStrength(state.ai)
	aiDetails.passed = state.ai.passed
	aiDrawPile.count = state.ai.drawPile.size()
	aiDiscardPile.count = state.ai.discardPile.size()
	
	# Battlefield
	for i in 3:
		var playerRow: int = playerRows[i].rowIndex
		playerRows[i].totalStrength = state.getRowStrength(state.player, playerRow)
		playerRows[i].units = state.player.getRow(playerRow)
		
		var aiRow: int = aiRows[i].rowIndex
		aiRows[i].totalStrength = state.getRowStrength(state.ai, aiRow)
		aiRows[i].units = state.ai.getRow(aiRow)
	
	# Show the changes
	await get_tree().process_frame
