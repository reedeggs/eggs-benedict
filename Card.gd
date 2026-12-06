extends Control
var text = "red"
var value = "" 
var original_position = Vector2.ZERO
var i = 0
var is_up = false
var x = 0
var true_hand = []
static var current_card: Variant = null
var newdeck = CompleteDeck.saved_array.duplicate()
func _ready():
	true_hand = Gameplay.saved_hand.duplicate()
	size = Vector2(150,220)
	position = Vector2(400 + float(i) * 160, 800)
	x = i
	original_position = position
	var label = Label.new()
	label.text = "A CARD"
	label.position = Vector2(20, 20)
	add_child(label)
	print(value)

func _on_button_mouse_entered() -> void:
	position.y = original_position.y - 200

func _on_button_mouse_exited() -> void:
	if is_up == false:
		position.y = original_position.y


func _on_button_pressed() -> void:
	value = true_hand[i]
	print(value)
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
		
