extends Node2D
var hand_container: Node
var heat_points = 0
var deck_size = 20
var hand = []
var deck = []
var saved_hand = []
var min_one_main = true
var new_card = null
var original_position = Vector2.ZERO
var main_val = ""
var comp_val = ""
var misc_val = ""
static var current_card: Variant = null
@export var card_scene: PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hand_container = find_child("HandContainer", true, false)
	print(hand_container)
	deck = CompleteDeck.saved_array.duplicate()
	
	print(deck)
	deck.shuffle()
	for i in range(6):
		hand.append(deck.pop_back())
		print(hand)
		print(hand_container)
	Gameplay.saved_hand = hand.duplicate()
	display_your_hand()
	pass
	 # Replace with function body.

func _start_level():
	if heat_points == 101:
		print ("NEXT COOK-OFF")
		heat_points = 0
		
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func display_your_hand():
	if card_scene == null:
		print("error")
		return
		
	for i in range(hand.size()):
		var new_card = card_scene.instantiate()
		new_card.i = i
		get_tree().current_scene.add_child(new_card)
		new_card.position = Vector2(400 + float(i) * 160, 800)
		current_card = null
		
		
	#var new_card = card_scene.instantiate()
	#hand_container.add_child(new_card)
	#new_card.set_card_value(card) 
	#print(hand_container.get_child_count())

func _play_cards() -> void:
	if min_one_main == true:
		print("egg") 
	else:
		print("not work")
		
var raised_card = null
func raise_card():
	if raised_card != null and is_instance_valid(raised_card):
		raised_card.lower_card()
	raised_card = new_card
	new_card.position.y = original_position.y - 200

func lower_card():
	if raised_card == new_card:
		raised_card = null
	new_card.position.y = new_card.original_position
	new_card.is_up = false


func _on_empty_space_main_pressed() -> void:
	if current_card != null and is_instance_valid(current_card):
		main_val = current_card.value
		print(main_val)
