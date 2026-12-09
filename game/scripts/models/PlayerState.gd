class_name PlayerState extends RefCounted

var name: String = "User"
var deck: DeckData = null
var wins: int = 0
var passed: bool = false

var drawPile: Array[CardData] = []
var discardPile: Array[CardData] = []
var hand: Array[CardData] = []

# Split into multiple variables because Godot does not support 2d typed arrays
var frontRow: Array[UnitState] = []
var middleRow: Array[UnitState] = []
var backRow: Array[UnitState] = []

func _init(data: DeckData = null) -> void:
	if data == null: return
	
	self.deck = data
	
	for card in data.cards:
		drawPile.append(card.duplicate())
	drawPile.shuffle()

func clone() -> PlayerState:
	var copy = PlayerState.new()
	
	copy.deck = deck
	copy.drawPile = drawPile.duplicate()
	copy.hand = hand.duplicate()
	copy.name = name
	copy.wins = wins
	copy.passed = passed
	
	for row in 3:
		for unit: UnitState in getRow(row):
			copy.getRow(row).append(unit.clone())
	
	return copy

func getRow(index: int) -> Array[UnitState]:
	if index == 0: return frontRow
	elif index == 1: return middleRow
	elif index == 2: return backRow
	else:
		push_error("Accessing out of bounds row: %d on playerState (name): %s", index, name)
		return []

func isOut() -> bool:
	return passed

func addUnit(data: CardData, row: int, twin: bool = false) -> UnitState:
	if data.type != CardData.Type.UNIT:
		printerr("Cannot add a unit with data from a card that isn't a unit!")
		return
	
	var unit: UnitState = UnitState.new(data)
	unit.isTwin = twin
	getRow(row).append(unit)
	return unit

func destroyUnit(rowIndex: int, unitIndex: int) -> void:
	var unit: UnitState = getRow(rowIndex).pop_at(unitIndex)
	if !unit.isTwin:
		discardPile.append(unit.data)

func clearRow(rowIndex: int) -> void:
	for i in getRow(rowIndex).size():
		# Destroy the first unit on the list each cycle
		destroyUnit(rowIndex, 0)

func clearUnits() -> void:
	for row in 3:
		clearRow(row)

func drawCards(count: int = 1) -> void:
	for i in min(count, drawPile.size()):
		if hand.size() >= 15: # 15 cards max
			discardPile.append(drawPile.pop_back())
		else:
			hand.append(drawPile.pop_back())

func getTotalHandStrength() -> int:
	var total: int = 0
	
	for card in hand:
		if card.type == CardData.Type.UNIT:
			total += card.strength
	
	return total

func getAverageDeckStrength() -> float:
	var total: float = 0.0
	var count: int = 0
	
	for card in deck.cards:
		if card.type == CardData.Type.UNIT:
			total += card.strength
			count += 1
	
	return total / max(count, 1)
