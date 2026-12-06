extends Node2D
var heat_points = 0
var deck_size = 20
var hand = []
var deck = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	deck = CompleteDeck.saved_array.duplicate()
	print(deck)
	deck.shuffle()
	for i in range(6):
		hand.append(deck[i])
		print(hand)
	pass
	 # Replace with function body.

func _start_level():
	if heat_points == 101:
		print ("NEXT COOK-OFF")
		heat_points = 0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
