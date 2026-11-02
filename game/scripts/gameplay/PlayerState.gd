class_name PlayerState
extends RefCounted

@export var name: String = "User"

@export var drawPile: Array[Card] = []
@export var discardPile: Array[Card] = []
@export var hand: Array[Card] = []

@export var battlefieldRows: Array[Array] = [[], [], []]
@export var rowStrengths: Array[int] = [0, 0, 0]
@export var totalStrength: int = 0

@export var roundWins: int = 0

# Records the total strength for each round
@export var roundRecords: Array[int] = []

func CalculateStrength() -> void:
	totalStrength = 0
	
	for i in range(rowStrengths.size()):
		rowStrengths[i] = 0
		for unit: Unit in battlefieldRows[i]:
			# ToDo: Check for weather effects here (only add 1)
			rowStrengths[i] += unit.strength
		totalStrength += rowStrengths[i]
