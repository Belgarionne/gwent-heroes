extends Control

@onready var playerHand = %PlayerHand
@onready var playerDetails = %PlayerDetails
@onready var aiDetails = %AIDetails

var aiRows: Array[BattleRowView]
var playerRows: Array[BattleRowView]

var players: Array[PlayerState] = []

var selectedCardIndex = -1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Shouldn't happen if using normal scene flow, this is just for individual testing
	if (Globals.playerDeck == null):
		Globals.playerDeck = preload("res://resources/TestDeck.tres")
		Globals.aiDeck = preload("res://resources/TestDeck.tres")
	
	setupMatch()
	
	playerHand.cardSelected.connect(selectCard)
	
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
	
	# Only need to hand row select events for the player (AI doesn't use input signals)
	for row in playerRows:
		row.rowSelected.connect(func(index): selectRow(players[0], index))
	
	afterAction()

func setupMatch() -> void:
	var player = PlayerState.new()
	for card in Globals.playerDeck.cards:
		player.drawPile.append(card.duplicate())
	player.drawPile.shuffle()
	
	var ai = PlayerState.new()
	for card in Globals.aiDeck.cards:
		ai.drawPile.append(card.duplicate())
	ai.drawPile.shuffle()
	
	players = [player, ai]
	
	for p in players:
		drawCards(p, 10)

func selectCard(index: int) -> void:
	if index == selectedCardIndex:
		selectedCardIndex = -1
	else:
		selectedCardIndex = index
	print("Selected card at: " + str(selectedCardIndex))

func selectRow(state: PlayerState, row: int) -> void:
	if selectedCardIndex >= 0:
		playCard(state, selectedCardIndex, row)

func playCard(player: PlayerState, cardIndex: int, row: int) -> void:
	var card: CardData = player.hand[cardIndex]
	
	if card.type == CardData.Type.UNIT:
		print("Playing Unit at row: " + str(row))
		player.battlefieldRows[row].append(card)
	else:
		print("Playing a non-unit card at row: " + str(row))
	
	player.hand.pop_at(cardIndex)
	selectedCardIndex = -1
	afterAction()
	
	# ToDo: Alternate turns here

func drawCards(player: PlayerState, count: int) -> void:
	for i in count:
		if player.drawPile.is_empty(): return
		player.hand.append(player.drawPile.pop_back())

func afterAction() -> void:
	recalculateStrengths()
	refreshViews()

func recalculateStrengths() -> void:
	for player in players:
		player.totalStrength = 0
		var rowIndex = 0
		for row in player.battlefieldRows:
			player.rowStrengths[rowIndex] = 0
			for unit: CardData in row:
				player.totalStrength += unit.strength
				player.rowStrengths[rowIndex] += unit.strength
			rowIndex += 1

func refreshViews() -> void:
	playerHand.cards = players[0].hand
	
	playerDetails.wins = players[0].wins
	playerDetails.strength = players[0].totalStrength
	
	aiDetails.wins = players[1].wins
	aiDetails.strength = players[1].totalStrength
	
	for i in 3:
		playerRows[i].totalStrength = players[0].rowStrengths[playerRows[i].rowIndex]
		playerRows[i].units.assign(players[0].battlefieldRows[playerRows[i].rowIndex])
		playerRows[i].refresh(players[0])
		
		aiRows[i].units.assign(players[1].battlefieldRows[aiRows[i].rowIndex])
		aiRows[i].totalStrength = players[1].rowStrengths[aiRows[i].rowIndex]
