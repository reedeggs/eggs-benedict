extends Node2D
@export var heat_sprites: Array[Texture2D]
# This variable documents the current size of the deck at all times (used for validation and for randomization)
var deck_size = 0
# Array containing all cards present in the deck
var deck = []
# Saved version of above deck used for scene saving
var saved_array = []
# Called when the node enters the scene tree for the first time.
func _ready():
	pass
		
# When a card (button) is pressed, it ensures it can fit into deck and appends it to the deck if possible
func _add_to_deck(button_name):
	var card_resource = load("res://cards/" + button_name + ".tres")
	print("Loading: ", button_name)
	print("Loaded resource: ", card_resource)
	if card_resource == null:
		print("couldnt find card", button_name)
		return
	if deck_size < 20:
		if deck.count(card_resource) < 20:
			deck_size += 1
			deck.append(card_resource)
		else:
			print("Too many instances of one card")
	else:
		print("Your kitchen is too big!")
	
	print(deck_size)
	print(deck)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

# This function validates that the size of the deck is at least 20
func _deck_verification():
	if deck_size > 20:
		print ("Your deck is too large")
	elif deck_size < 20:
			print ("Your deck is too small")
	else:
		print ("Your deck is the perfect size, please continue!")
		CompleteDeck.saved_array = deck.duplicate()
		get_tree().change_scene_to_file("res://gameplay.tscn")
	pass 
