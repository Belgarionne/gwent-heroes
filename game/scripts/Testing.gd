extends Control

var ai: AIBrain
var state: MatchState

var decks = [
	preload("res://resources/decks/Avengers.tres"),
	preload("res://resources/decks/JusticeLeague.tres"),
	preload("res://resources/decks/HeavyHitters.tres"),
	preload("res://resources/decks/WeatherControl.tres")
]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ai = AIBrain.new()
	
	# Run tests here
	Globals.playerDeck = decks[0]
	Globals.aiDeck = decks[3]
	
	# 10 test matches
	var player1Wins = 0
	var player2Wins = 0
	var draws = 0
	
	var matchCount = 100
	for i in matchCount:
		var winner = await runMatch()
		
		if winner == 0: player1Wins += 1
		elif winner == 1: player2Wins += 1
		else: draws += 1
	
	# Results
	print("\n====================")
	
	print("Testing Results:")
	
	print("Player 1 Total Wins: ", player1Wins)
	print("Player 2 Total Wins: ", player2Wins)
	print("Total Draws: ", draws)
	print("Player 1 Win Rate %: ", (player1Wins / float(matchCount)) * 100.0, "%")
	print("Player 2 Win Rate %: ", (player2Wins / float(matchCount)) * 100.0, "%")
	print("Draw Rate %: ", (draws / float(matchCount)) * 100.0, "%")

func runMatch() -> int:
	if not is_node_ready(): await ready
	
	print("\n====================")
	
	print("Player1 Deck: ", Globals.playerDeck.name)
	print("Player2 Deck: ", Globals.aiDeck.name)
	
	Globals.matchRecords.clear()
	state = MatchState.new(Globals.playerDeck, Globals.aiDeck)
	
	state.player.drawCards(10)
	state.ai.drawCards(10)
	
	state.turn = randi_range(0, 1)
	
	print("First turn = ", state.turn)
	
	await get_tree().process_frame
	
	var turnCount = 0
	while true:
		if state.isRoundOver():
			state.resolveRound(state.getRoundWinner())
			
			if state.isMatchOver():
				break
			
			state.reset()
		
		state.advanceTurn()
		
		var action: int = ai.getAction(state, state.turn)
		if action < 0:
			state.passRound(state.getPlayer(state.turn))
		else:
			state.playCard(state.getPlayer(state.turn), action)
		
		print("[ ", turnCount, " ] Strength = ", state.getTotalStrength(state.getPlayer(0)), " : ", state.getTotalStrength(state.getPlayer(1)))
		turnCount += 1
		# Optional wait for process frame. Slows down simulation, but reduces load
		#await get_tree().process_frame
	
	print("Results: \n", str(Globals.matchRecords))
	
	var wins1 = 0
	var wins2 = 0
	for record in Globals.matchRecords:
		if record[0] > record[1]: wins1 += 1
		elif record[1] > record[0]: wins2 += 1
	
	if wins1 > wins2:
		print("Victory for Player 1.")
		return 0
	elif wins2 > wins1:
		print("Victory for Player 2.")
		return 1
	else:
		print("DRAW")
		return -1
