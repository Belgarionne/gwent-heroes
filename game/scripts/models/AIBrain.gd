class_name AIBrain extends RefCounted

var roundValue: float = 30.0
var cardValue: float = 4.0
var maxLead: float = 10.0
var spendRatio: float = 0.5
var scoreNoise: float = 0.5

func getAction(state: MatchState, playerIndex: int = 1) -> int:
	var hand: Array[CardData] = state.getPlayer(playerIndex).hand
	
	# Default action is to pass
	var bestAction: int = -1
	var bestScore: float = evaluateState(state.simulateAction(-1, playerIndex), playerIndex)
	
	# Calculate a score for each card in the hand and choose the best one
	for i in hand.size():
		var simScore: float = evaluateState(state.simulateAction(i, playerIndex), playerIndex)
		simScore += randf_range(-scoreNoise, scoreNoise) * roundValue # Add some randomness to decisions
		
		if simScore > bestScore:
			bestScore = simScore
			bestAction = i
	
	return bestAction

func evaluateState(state: MatchState, myIndex: int) -> float:
	var foeIndex: int = 1 - myIndex
	var me: PlayerState = state.getPlayer(myIndex)
	var foe: PlayerState = state.getPlayer(foeIndex)
	
	var lead: int = state.getTotalStrength(me) - state.getTotalStrength(foe)
	var handEcomomy: float = cardValue * (me.hand.size() - foe.hand.size())
	
	# Round ended, highest lead is guaranteed to win
	if state.isRoundOver():
		var won = state.getRoundWinner() == myIndex
		return roundValue * (1000.0 if won else 0.0) + handEcomomy
	
	var projected: float = lead
	if me.passed and !foe.passed:
		projected -= foe.hand.size() * foe.getAverageDeckStrength() * spendRatio
	
	var winChance = 1.0 / (1.0 + exp(-projected / maxLead))
	
	return roundValue * winChance + handEcomomy
