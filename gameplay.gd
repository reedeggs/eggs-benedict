extends Node2D
var hand_container: Node
var heat_points = 0
var deck_size = 20
var hand = []
var deck = []
var min_one_main = true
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
	for card in hand:
		var new_card = card_scene.instantiate()
		get_tree().current_scene.add_child(new_card)
	#var new_card = card_scene.instantiate()
	#hand_container.add_child(new_card)
	#new_card.set_card_value(card) 
	#print(hand_container.get_child_count())

func _play_cards() -> void:
	if min_one_main == true:
		print("egg")
		display_your_hand()
	else:
		print("not work")
