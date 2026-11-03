class_name PlayerState extends RefCounted

@export var name: String = "User"
@export var wins: int = 0

@export var drawPile: Array[CardData] = []
@export var hand: Array[CardData] = []

@export var battlefieldRows: Array[Array] = [[], [], []]
@export var rowStrengths: Array[int] = [0, 0, 0]
@export var totalStrength: int = 0
