extends Control
@export var data: CardVal
var text = "red"
var value = "" 
var original_position = Vector2.ZERO
var i = 0
var is_up = false
var x = 0
var true_hand = []
var newdeck = CompleteDeck.saved_array.duplicate()
var gameplay: Node

func _ready():
	original_position = position
	true_hand = GameManager.saved_hand.duplicate()
	
	size = Vector2(104,144)
	position = Vector2(400 + float(i) * 160, 800)
	x = i
	
	original_position = position
	print("poop: ", data)
	print("poop: ", typeof(data))
	if data != null:
		value = str(data.Card_Base)
		
		$Label.text = data.Card_Name
		$TextureRect.texture = data.Card_Sprite
	#value = true_hand[i]

func _on_button_mouse_entered() -> void:
	print("up")
	position.y = original_position.y - 200

func _on_button_mouse_exited() -> void:
	if is_up == false:
		position.y = original_position.y

func _on_button_pressed() -> void:
	print(value)
	
	if gameplay.current_card == self:
		position.y = original_position.y
		is_up = false
		gameplay.current_card = null
		return

	if gameplay.current_card != null and is_instance_valid(gameplay.current_card):
		gameplay.current_card.position.y = gameplay.current_card.original_position.y
		gameplay.current_card.is_up = false

	position.y = original_position.y - 200
	is_up = true
	gameplay.current_card = self

		
