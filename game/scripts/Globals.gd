extends Node

enum User { PLAYER = 0, AI = 1 }
enum BattlefieldRow { FRONT = 0, MIDDLE = 1, BACK = 2 }

var playerDeck: Deck = null
var aiDeck: Deck = null

var player: User
var ai: User
var users: Array[User] = [player, ai]
