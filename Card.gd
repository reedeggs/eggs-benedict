extends Control
var text = "red"
var value = "" 
func set_value(new_value):
	value = str(new_value)
var original_position = Vector2.ZERO
var i = 0
var is_up = false
static var current_card: Variant = null
func _ready():
	size = Vector2(150,220)
	position = Vector2(400 + float(i) * 160, 800)
	original_position = position
	var label = Label.new()
	label.text = "A CARD"
	label.position = Vector2(20, 20)
	add_child(label)

func _on_button_mouse_entered() -> void:
	position.y = original_position.y - 200

func _on_button_mouse_exited() -> void:
	if is_up == false:
		position.y = original_position.y


func _on_button_pressed() -> void:
	if current_card != null and is_instance_valid(current_card):
		current_card.position.y = current_card.original_position.y
		current_card.is_up = false
	if current_card == self:
		position.y = original_position.y
		current_card = null
		return
	if is_up == false:
		position.y = original_position.y - 200
		is_up = true
		current_card = self
	elif is_up == true:
		position.y = original_position.y
		is_up = false
		current_card = null
		
