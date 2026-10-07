class_name UnitCard
extends Card

@export var strength: int = 0
@export var row: int = 0 # From front (0) to back (> 0)

# ToDo: add ability data here

func Play(user: User) -> bool:
	super(user) # Just for debug printing
	
	user.battlefieldRows[row].append(Unit.new(self))
	user.CalculateStrength()
	
	return true
