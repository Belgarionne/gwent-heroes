@tool
extends Label

@export var maxFontSize: int = 32
@export var minFontSize: int = 10

func _ready() -> void:
	# Crucial: prevents the label from growing past its bounded box
	clip_text = true 
	item_rect_changed.connect(updateSize)
	updateSize()

func _set(property: StringName, value: Variant) -> bool:
	if property == &"text":
		text = value
		updateSize()
		return true
	return false

func updateSize() -> void:
	if text.is_empty():
		return
	
	# Reset to max size first
	#add_theme_font_size_override("font_size", maxFontSize)
	
	var font: Font = get_theme_font("font")
	
	# Force a font/text engine update so line counts are accurate
	await get_tree().process_frame 
	
	var parentSize: Vector2 = get_parent_control().size
	var currentSize: int = int(parentSize.y)
	var textSize: Vector2 = font.get_string_size(text, horizontal_alignment, -1, currentSize)
	
	while currentSize >= minFontSize and (textSize.x > parentSize.x or textSize.y > parentSize.y):
		currentSize -= 1
		textSize = font.get_string_size(text, horizontal_alignment, -1, currentSize)
	
	if (currentSize < minFontSize):
		visible = false
	else:
		visible = true
		add_theme_font_size_override("font_size", currentSize)
