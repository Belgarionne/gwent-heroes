class_name PlayerState extends RefCounted

var name: String = "User"
var wins: int = 0
var passed: bool = false

var drawPile: Array[CardData] = []
var hand: Array[CardData] = []

# Split into multiple variables because Godot does not support 2d typed arrays
var frontRow: Array[UnitState] = []
var middleRow: Array[UnitState] = []
var backRow: Array[UnitState] = []

func _init(deck: DeckData) -> void:
	for card in deck.cards:
		drawPile.append(card.duplicate())
	drawPile.shuffle()

func getRow(index: int) -> Array[UnitState]:
	if index == 0: return frontRow
	elif index == 1: return middleRow
	elif index == 2: return backRow
	else:
		push_error("Accessing out of bounds row: %d on playerState (name): %s", index, name)
		return []

func addUnit(data: CardData, row: int) -> void:
	if data.type != CardData.Type.UNIT:
		printerr("Cannot add a unit with data from a card that isn't a unit!")
		return
	
	var unit: UnitState = UnitState.new(data)
	getRow(row).append(unit)

func clearUnits() -> void:
	for i in 3:
		getRow(i).clear()

func drawCards(count: int = 1) -> void:
	for i in count:
		hand.append(drawPile.pop_back())
