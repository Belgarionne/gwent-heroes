class_name PlayerState extends RefCounted

@export var name: String = "User"
@export var wins: int = 0
@export var passed: bool = false

@export var drawPile: Array[CardData] = []
@export var hand: Array[CardData] = []

# Split into multiple variables because Godot does not support 2d typed arrays
@export var frontRow: Array[CardData] = []
@export var middleRow: Array[CardData] = []
@export var backRow: Array[CardData] = []

func _init(deck: DeckData) -> void:
	for card in deck.cards:
		drawPile.append(card.duplicate())
	drawPile.shuffle()

func getRow(index: int) -> Array[CardData]:
	if index == 0: return frontRow
	elif index == 1: return middleRow
	elif index == 2: return backRow
	else:
		push_error("Accessing out of bounds row: %d on playerState (name): %s", index, name)
		return []

func addUnit(unit: CardData, row: int) -> void:
	getRow(row).append(unit.duplicate())

func clearUnits() -> void:
	for i in 3:
		getRow(i).clear()

func drawCards(count: int = 1) -> void:
	for i in count:
		hand.append(drawPile.pop_back())
