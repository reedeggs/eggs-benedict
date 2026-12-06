extends Control
var text = "red"
func set_card_value(value):
	text = str(value)
func _ready():
	size = Vector2(150,220)
	position = Vector2(150, 220)
	
	var label = Label.new()
	label.text = "A CARD"
	label.position = Vector2(20, 20)
	add_child(label)
