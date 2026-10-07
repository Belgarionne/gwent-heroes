@export var name: String = "User"

@export var drawPile: Array[Card] = []
@export var discardPile: Array[Card] = []

@export var hand: Array[Card] = []

@export var unitRows: Array[Array] = [[], [], []]

@export var roundWins: int = 0

# Records the total strength for each round
@export var roundRecords: Array[int] = []
