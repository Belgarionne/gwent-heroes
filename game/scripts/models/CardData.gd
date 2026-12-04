class_name CardData extends Resource

enum Type { UNIT, WEATHER }
enum Row { NONE = -1, FRONT = 0, MIDDLE = 1, BACK = 2 }

@export var name: String = "Card"
@export var type: Type = Type.UNIT
@export var description: String = "Description"
@export var image: Texture2D = null
@export var strength: int = 0
@export var row: Row = Row.FRONT
