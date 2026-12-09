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

@onready var selectedCardLabel: Label=%SelectedCardLabel
@onready var weatherLabel: Label=%WeatherLabel
@onready var passButton: Button = %PassButton

var aiRows: Array[BattleRowView]
var playerRows: Array[BattleRowView]

var state: MatchState = null
var aiBrain: AIBrain = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Shouldn't happen if using normal scene flow, this is just for individual testing
	if (Globals.playerDeck == null):
		Globals.playerDeck = preload("res://resources/decks/Avengers.tres")
		Globals.aiDeck = preload("res://resources/decks/Avengers.tres")
	
	Globals.matchRecords.clear()
	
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
	
	for row in 3:
		playerRows[row].unitSelected.connect(selectUnit)
		aiRows[row].unitSelected.connect(selectUnit)
	
	passButton.pressed.connect(func(): passRound(state.player))
	playerHand.cardSelected.connect(func(index: int): selectCard(0, index))
	playerHand.cardDoubleSelected.connect(func(index: int): playCard(state.player, index))
	
	passButton.disabled = true
	selectedCard.card = null
	
	refreshViews()
	
	state.turn = -1
	
	# Small animation for drawing cards
	for i in 10:
		state.player.drawCards(1)
		state.ai.drawCards(1)
		refreshViews()
		await get_tree().create_timer(0.5).timeout
	
	await get_tree().create_timer(0.5).timeout
	
	state.turn = randi_range(0, 1)
	
	afterAction()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		deselectCard(0)

func selectUnit(unit: UnitState) -> void:
	deselectCard(0)
	selectedCard.card = unit.data
	fillDescription()

func selectCard(playerIndex: int, cardIndex: int) -> void:
	if playerIndex == 0 and state.turn == 0:
		playerHand.selectedIndex = cardIndex
		
		if playerHand.selectedIndex >= 0:
			selectedCard.card = state.player.hand[cardIndex] if cardIndex >= 0 else null
			fillDescription()
		
		var row: int = state.player.hand[cardIndex].row if cardIndex >= 0 and state.player.hand[cardIndex].type == CardData.Type.UNIT else -1
		setRowHighlight(row)
	
	elif playerIndex == 1 and state.turn == 1:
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
	
	# Deselect both players cards
	deselectCard(0)
	deselectCard(1)
	
	state.advanceTurn()
	
	var playerActive: bool = !state.player.isOut() and state.turn == 0
	var aiActive: bool = !state.ai.isOut() and state.turn == 1
	
	passButton.disabled = !playerActive
	playerHand.active = playerActive
	aiHand.active = aiActive
	selectedCard.card = null
	
	refreshViews()
	
	# End the round
	if state.isRoundOver():
		await get_tree().create_timer(1.5).timeout
		state.resolveRound(state.getRoundWinner())
		refreshViews()
		await get_tree().create_timer(1).timeout
		
		if state.isMatchOver():
			get_tree().change_scene_to_file("res://scenes/MatchResult.tscn")
			return
		
		state.reset()
		
		afterAction()
		return
	
	if state.turn == 1:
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
			await get_tree().create_timer(randf_range(0.5, 1.5)).timeout
	
	# Now find the actual card it will play
	var action = aiBrain.getAction(state, playerIndex)
	
	if action == -1:
		await get_tree().create_timer(0.5).timeout
		passRound(me)
	else:
		selectCard(playerIndex, action)
		await get_tree().create_timer(1.5).timeout
		playCard(me, action)

func setRowHighlight(index: int) -> void:
	for row in playerRows:
		row.highlighted = false
	fillDescription()
	if index >= 0:
		playerRows[index].highlighted = true

func refreshViews() -> void:
	weatherCard.card = state.weather
	fillDescription()
	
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

func fillDescription() -> void:
	var description: String = "Weather"
	
	if weatherCard.card != null:
		if weatherCard.card.row == -1:
			description = "No weather effects"
		else:
			match weatherCard.card.row:
				CardData.Row.FRONT:
					description = "Front "
				CardData.Row.MIDDLE:
					description = "Middle "
				CardData.Row.BACK:
					description = "Back "
			description += "row strength becomes 1"
	
	weatherLabel.text = description
	
	description = ""
	if selectedCard.card != null:
		if selectedCard.card.type == CardData.Type.WEATHER:
			if selectedCard.card.row == -1:
				description = "Clears all weather"
			else:
				match selectedCard.card.row:
					CardData.Row.FRONT:
						description = "Front "
					CardData.Row.MIDDLE:
						description = "Middle "
					CardData.Row.BACK:
						description = "Back "
				description += "Row Card strength becomes 1"
		
		for effect in selectedCard.card.effects:
			if effect == CardData.EFFECT.TWIN:
				description+="Ability: Duplicate\n"
			elif effect == CardData.EFFECT.RESURRECT:
				description += "Ability: Draw from the discard\n"
			elif effect == CardData.EFFECT.DRAW:
				description += "Ability: Draw a card\n"
			elif effect == CardData.EFFECT.EXECUTE:
				description += "Ability: Destroy the strongest enemy\n"
			elif effect == CardData.EFFECT.SNAP:
				description += "Ability: Clear row\n"
	
	if description == "":
		description = "Selected Card"
	selectedCardLabel.text = description
