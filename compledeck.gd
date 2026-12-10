extends Node2D
@export var heat_sprites: Array[Texture2D]
# This variable documents the current size of the deck at all times (used for validation and for randomization)
var deck_size = 0
var current_page = 0
# Array containing all cards present in the deck
var deck = []
# Saved version of above deck used for scene saving
var saved_array = []
# Called when the node enters the scene tree for the first time.
func _ready():
	var pantry = find_child("Pantry", true, false)
	if pantry == null:
		return
	var slot_index = 0
	for child in pantry.get_children():
		if child is BaseButton:
			child.pressed.connect(_remove_card.bind(slot_index))
			slot_index += 1
# When a card (button) is pressed, it ensures it can fit into deck and appends it to the deck if possible
func _add_to_deck(button_name):
	if deck_size < 27:
		var card_resource = load("res://cards/" + button_name + ".tres")
		var plus_slot = str(deck_size)
		var card_node = get_node("Pantry/Button" + plus_slot + "/Card")
		card_node.texture = card_resource.Card_Sprite
		print("Loading: ", button_name)
		print("Loaded resource: ", card_resource)
		if card_resource == null:
			print("couldnt find card", button_name)
			return
		if deck.count(card_resource) < 27:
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
func _remove_card(slot_number):
	deck.remove_at(slot_number)
	deck_size -= 1
	for i in range(slot_number, 26):
		var num = str(i)
		var num_2 = str(i+1)
		var changing_card = get_node("Pantry/Button" + num + "/Card")
		var changed_card = get_node("Pantry/Button" + num_2 + "/Card")
		if changed_card.texture == null:
			changing_card.texture = null
		else:
			changing_card.texture = changed_card.texture
	get_node("Pantry/Button26/Card").texture = null
		
# This function validates that the size of the deck is at least 20
func _deck_verification():
	if deck_size > 27:
		print ("Your deck is too large")
	elif deck_size < 27:
			print ("Your deck is too small")
	else:
		print ("Your deck is the perfect size, please continue!")
		CompleteDeck.saved_array = deck.duplicate()
		get_tree().change_scene_to_file("res://gameplay.tscn")
	pass 
	
func shift_cards_right():
	if current_page < 5:
		current_page += 1
		var page = get_node("ButtonHolders" + str(current_page))
		page.hide()
		page = get_node("ButtonHolders" + str(current_page + 1))
		page.show()

func shift_cards_left():
	if current_page != 0:
		var page = get_node("ButtonHolders" + str(current_page + 1))
		page.hide()
		page = get_node("ButtonHolders" + str(current_page))
		page.show()
		current_page -= 1
	
