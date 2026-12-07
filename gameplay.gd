extends Node2D
var hand_container: Node
var heat_points = 0
var deck_size = 20
var hand = []
var dup_hand = []
var deck = []
var saved_hand = []
var min_one_main = 0
var new_card = null
var original_position = Vector2.ZERO
var main_val = ""
var comp_val = ""
var misc_val = ""
var current_card = null
var main_card_data = null
var comp_card_data = null
var misc_card_data = null
var main_slot_filled = false
var comp_slot_filled = false
var misc_slot_filled = false
var this_main = false
var turns = 0
@export var card_scene: PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hand_container = find_child("HandContainer", true, false)
	print(hand_container)
	deck = CompleteDeck.saved_array.duplicate()
	for card in deck:
		print(card, " Type: ", typeof(card))
	print(deck)
	deck.shuffle()
	form_hand()
	
func form_hand():
	for i in range(6):
		hand.append(deck.pop_front())
		print(hand)
		print(hand_container)
	saved_hand = hand.duplicate()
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
		print("no scene")
		return
	dup_hand.clear()
	for i in range(hand.size()):
		new_card = card_scene.instantiate()
		new_card.gameplay = self
		new_card.i = i
		new_card.data = hand[i]
		new_card.position = Vector2(400 + float(i) * 160, 800)
		dup_hand.append(new_card)
		get_tree().current_scene.add_child(new_card)
	current_card = null
	print("bl", dup_hand)
		
		
	#var new_card = card_scene.instantiate()
	#hand_container.add_child(new_card)
	#new_card.set_card_value(card) 
	#print(hand_container.get_child_count())
func remove_card(card):
	var dup_index = dup_hand.find(card)
	if dup_index == -1:
		print("!!")
		return
	hand.remove_at(dup_index)
	dup_hand.remove_at(dup_index)
	card.queue_free()
	for i in range(dup_hand.size()):
		var c = dup_hand[i]
		c.i = i
		c.original_position = Vector2(400 + float(i) * 160, 800)
		c.position = c.original_position
	current_card = null
	
func readd_card():
	hand.append(main_card_data)
	new_card = card_scene.instantiate()
	new_card.gameplay = self
	new_card.i = 0
	new_card.data = hand[hand.size()-1]
	dup_hand.append(new_card)
	get_tree().current_scene.add_child(new_card)
	for i in range(dup_hand.size()):
		var c = dup_hand[i]
		c.i = i
		c.original_position = Vector2(400 + float(i) * 160,800)
		c.position = c.original_position
		
func redo_card():
	hand.append(comp_card_data)
	new_card = card_scene.instantiate()
	new_card.gameplay = self
	new_card.i = 0
	new_card.data = hand[hand.size()-1]
	dup_hand.append(new_card)
	get_tree().current_scene.add_child(new_card)
	for i in range(dup_hand.size()):
		var c = dup_hand[i]
		c.i = i
		c.original_position = Vector2(400 + float(i) * 160,800)
		c.position = c.original_position
		
func reforge_card():
	hand.append(misc_card_data)
	new_card = card_scene.instantiate()
	new_card.gameplay = self
	new_card.i = 0
	new_card.data = hand[hand.size()-1]
	dup_hand.append(new_card)
	get_tree().current_scene.add_child(new_card)
	for i in range(dup_hand.size()):
		var c = dup_hand[i]
		c.i = i
		c.original_position = Vector2(400 + float(i) * 160,800)
		c.position = c.original_position
		
func _play_cards() -> void:
	if min_one_main > 0:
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
	var selected = current_card
	if selected != null and is_instance_valid(selected) and $EmptySpaceMain/TextureRect.texture == null:
		if selected.data.Card_Type == "Main":
			main_card_data = selected.data
			main_val = selected.value
			print("Main val =", main_val)
			print(main_card_data.Card_Name)
			min_one_main += 1
			$EmptySpaceMain/TextureRect.texture = main_card_data.Card_Sprite
			remove_card(selected)
		else:
			return #ADD SOUND EFFECT ERROR HERE
	elif $EmptySpaceMain/TextureRect.texture != null:
		readd_card()
		min_one_main -= 1
		$EmptySpaceMain/TextureRect.texture = null
		main_card_data = null
		main_val = ""


func _on_empty_space_comp_pressed() -> void:
	var selected = current_card
	if selected != null and is_instance_valid(selected) and $EmptySpaceComp/TextureRent.texture == null:
		if selected.data.Card_Type == "Comp":
			comp_card_data = selected.data
			comp_val = selected.value
			print("Cval =", main_val)
			$EmptySpaceComp/TextureRent.texture = comp_card_data.Card_Sprite
			remove_card(selected)
		else:
			return #ADD SOUND EFFECT ERROR HERE
	elif $EmptySpaceComp/TextureRent.texture != null:
		redo_card()
		$EmptySpaceComp/TextureRent.texture = null
		comp_card_data = null
		comp_val = ""


func _on_empty_space_misc_pressed() -> void:
	var selected = current_card
	if selected != null and is_instance_valid(selected) and $EmptySpaceMisc/TextureRext.texture == null:
			misc_card_data = selected.data
			misc_val = selected.value
			print("mval =", misc_val)
			$EmptySpaceMisc/TextureRext.texture = misc_card_data.Card_Sprite
			if selected.data.Card_Type == "Main":
				min_one_main += 1
				this_main = true
			else:
				this_main = false
			remove_card(selected)
	elif $EmptySpaceMisc/TextureRext.texture != null:
		if this_main == true:
			min_one_main -= 1
		reforge_card()
		$EmptySpaceMisc/TextureRext.texture = null
		misc_card_data = null
		misc_val = ""
		this_main = false	
