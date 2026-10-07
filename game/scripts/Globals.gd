extends Node

enum UserType { PLAYER = 0, AI = 1 }
enum BattlefieldRow { FRONT = 0, MIDDLE = 1, BACK = 2 }

var playerDeck: Deck = null
var aiDeck: Deck = null

var player: User = null
var ai: User = null
var users: Array[User] = [player, ai]
