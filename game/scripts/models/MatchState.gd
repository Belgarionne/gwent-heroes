class_name MatchState extends RefCounted

var player: PlayerState
var ai: PlayerState
var weather: CardData = null

var turn: int = 0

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
	return ai.isOut() and player.isOut()

func isMatchOver() -> bool:
	return player.wins >= 2 or ai.wins >= 2

func passRound(state: PlayerState) -> bool:
	if state.passed: return false
	
	state.passed = true
	return true

func playCard(state: PlayerState, cardIndex: int, twin: bool = false) -> bool:
	var card: CardData = state.hand[cardIndex]
	
	if card.type == CardData.Type.UNIT:
		state.addUnit(card, max(card.row, 0))
	elif card.type == CardData.Type.WEATHER:
		weather = card.duplicate()
	elif card.type == CardData.Type.SPECIAL:
		pass # No extra logic for special cards, just effects
	else:
		print("Playing an unhandled card: " + str(card.name))
	
	resolveEffects(state, card, twin)
	
	# Don't remove the card twice
	if twin == false:
		state.hand.pop_at(state.hand.find(card)) # In case the hand changes
		state.discardPile.append(card)
	
	recalculateUnitStrengths(player)
	recalculateUnitStrengths(ai)
	
	if state.hand.is_empty():
		state.passed = true
	
	return true

func resolveEffects(state: PlayerState, card: CardData, twin: bool = false) -> void:
	for effect in card.effects:
		# Duplicates this card
		if effect == CardData.EFFECT.TWIN:
			# Don't infinitely repeat twin cards
			if not twin:
				playCard(state, state.hand.find(card), true)
		
		# Returns a random unit from the discard to your hand
		elif effect == CardData.EFFECT.RESURRECT:
			var unitsDiscarded: Array[CardData] = []
			for discard in state.discardPile:
				if discard.type == CardData.Type.UNIT:
					unitsDiscarded.append(discard)
			
			if not unitsDiscarded.is_empty():
				var discardedUnit: CardData = unitsDiscarded.pick_random()
				state.discardPile.remove_at(state.discardPile.find(discardedUnit))
				state.hand.append(discardedUnit)
		
		# Draws a card
		elif effect == CardData.EFFECT.DRAW:
			state.drawCards(1)
		
		# Destroys the highest strength unit in the opponents battlefield
		elif effect == CardData.EFFECT.EXECUTE:
			var foe: PlayerState = ai if state == player else player
			
			var strongestUnit = null
			for row in 3:
				for unit in foe.getRow(row):
					if strongestUnit == null or unit.strength > strongestUnit.strength:
						strongestUnit = unit
			
			if strongestUnit != null:
				var rowIndex: int = strongestUnit.data.row
				foe.getRow(rowIndex).remove_at(foe.getRow(rowIndex).find(strongestUnit))
		
		# Clears the row this card is played on both sides of the battlefield
		elif effect == CardData.EFFECT.SNAP:
			var foe: PlayerState = ai if state == player else player
			var rowIndex: int = card.row
			
			if rowIndex < 0:
				for i in 3:
					foe.getRow(i).clear()
					state.getRow(i).clear()
			else:
				foe.getRow(rowIndex).clear()
				state.getRow(rowIndex).clear()
			
			# Only keep this unit if it is one
			if card.type == CardData.Type.UNIT:
				state.addUnit(card, max(card.row, 0))

func advanceTurn() -> void:
	if isRoundOver(): return
	
	# Doesn't switch if other player is out
	var next = 1 - turn
	if !getPlayer(next).isOut():
		turn = next

func getRoundWinner() -> int:
	var lead = getTotalStrength(player) - getTotalStrength(ai)
	if lead > 0: return 0
	elif lead < 0: return 1
	else: return -1 # Draw (both players win)

func reset() -> void:
	for row in 3:
		player.getRow(row).clear()
		ai.getRow(row).clear()
	
	weather = null
	
	player.passed = player.hand.is_empty()
	ai.passed = ai.hand.is_empty()
	
	turn = randi_range(0, 1)
	
	recalculateUnitStrengths(player)
	recalculateUnitStrengths(ai)

func resolveRound(winner: int) -> void:
	if winner < 0:
		player.wins = min(player.wins + 1, 2)
		ai.wins = min(ai.wins + 1, 2)
	else:
		getPlayer(winner).wins += 1
	
	Globals.matchRecords.append([getTotalStrength(player), getTotalStrength(ai)])

# -1 simulates passing, positive or 0 values simulate playing that card
func simulateAction(action: int, playerIndex: int = 1) -> MatchState:
	var sim: MatchState = self.clone()
	
	# -1 means pass
	if action < 0:
		sim.passRound(sim.getPlayer(playerIndex))
	else:
		sim.playCard(sim.getPlayer(playerIndex), action)
	
	return sim
