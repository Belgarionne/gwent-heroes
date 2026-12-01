class_name MatchState extends RefCounted

var player: PlayerState
var ai: PlayerState
var weather: CardData = null

func _init(playerDeck: DeckData, aiDeck: DeckData) -> void:
	player = PlayerState.new(playerDeck)
	ai = PlayerState.new(aiDeck)

func getPlayer(playerIndex: int) -> PlayerState:
	if playerIndex == 0: return player
	elif playerIndex == 1: return ai
	else:
		push_error("Invalid player index: %d", playerIndex)
		return null

func getUnitStrength(player: PlayerState, rowIndex: int, unitIndex: int) -> int:
	if weather != null and weather.row == rowIndex:
		return 1
	
	return player.getRow(rowIndex)[unitIndex].strength

func getRowStrength(player: PlayerState, rowIndex: int) -> int:
	var result = 0
	for unitIndex in player.getRow(rowIndex).size():
		result += getUnitStrength(player, rowIndex, unitIndex)
	
	return result

func getTotalStrength(player: PlayerState) -> int:
	var result: int = 0
	for rowIndex in 3:
		result += getRowStrength(player, rowIndex)
	
	return result

func playCard(player: PlayerState, cardIndex: int) -> bool:
	var card: CardData = player.hand[cardIndex]
	
	if card.type == CardData.Type.UNIT:
		print("Playing Unit at row: " + str(card.row))
		player.addUnit(card, card.row)
	else:
		print("Playing a non-unit card at row: " + str(card.row))
	
	player.hand.pop_at(cardIndex)
	
	return true
