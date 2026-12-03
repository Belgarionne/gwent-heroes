class_name MatchState extends RefCounted

var player: PlayerState
var ai: PlayerState
var weather: CardData = null

func _init(playerDeck: DeckData = null, aiDeck: DeckData = null) -> void:
	player = PlayerState.new(playerDeck)
	ai = PlayerState.new(aiDeck)

func clone() -> MatchState:
	var copy = MatchState.new()
	
	copy.player = player.clone()
	copy.ai = ai.clone()
	copy.weather = weather.duplicate() if weather != null else null
	
	return copy

func getPlayer(playerIndex: int) -> PlayerState:
	if playerIndex == 0: return player
	elif playerIndex == 1: return ai
	else:
		push_error("Invalid player index: %d", playerIndex)
		return null

func getUnitStrength(state: PlayerState, rowIndex: int, unitIndex: int) -> int:
	if weather != null and weather.row == rowIndex:
		return 1
	
	return state.getRow(rowIndex)[unitIndex].data.strength

func getRowStrength(state: PlayerState, rowIndex: int) -> int:
	var result = 0
	for unitIndex in state.getRow(rowIndex).size():
		result += getUnitStrength(state, rowIndex, unitIndex)
	
	return result

func getTotalStrength(state: PlayerState) -> int:
	var result: int = 0
	for rowIndex in 3:
		result += getRowStrength(state, rowIndex)
	
	return result

func recalculateUnitStrengths(state: PlayerState) -> void:
	for rowIndex in 3:
		var row = state.getRow(rowIndex)
		for unitIndex in row.size():
			row[unitIndex].strength = getUnitStrength(state, rowIndex, unitIndex)

func isRoundOver() -> bool:
	return ai.passed and player.passed

func isMatchOver() -> bool:
	return isRoundOver() and (ai.wins >= 2 or player.wins >= 2)

func passRound(state: PlayerState) -> bool:
	if state.passed: return false
	
	state.passed = true
	return true

func playCard(state: PlayerState, cardIndex: int) -> bool:
	var card: CardData = state.hand[cardIndex]
	
	if card.type == CardData.Type.UNIT:
		state.addUnit(card, card.row)
	elif card.type == CardData.Type.WEATHER:
		weather = card.duplicate()
	else:
		print("Playing an unhandled card: " + str(card.name))
	
	state.hand.pop_at(cardIndex)
	state.discardPile.append(card)
	
	recalculateUnitStrengths(player)
	recalculateUnitStrengths(ai)
	
	return true

# -1 simulates passing, positive or 0 values simulate playing that card
func simulateAction(action: int, playerIndex: int = 1) -> MatchState:
	var sim: MatchState = self.clone()
	
	# -1 means pass
	if action < 0:
		sim.passRound(sim.getPlayer(playerIndex))
	else:
		sim.playCard(sim.getPlayer(playerIndex), action)
	
	return sim
