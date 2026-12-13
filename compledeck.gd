extends Node2D
@export var heat_sprites: Array[Texture2D]
@export var locked_texture: Texture2D
var deck_size = 0
var current_page = 0
var deck = []
var dup_deck = []
var salt_on = false
var pepper_on = false

func _ready():
	var pantry = find_child("Pantry", true, false)
	if pantry != null:
		var slot_index = 0
		for child in pantry.get_children():
			if child is BaseButton:
				child.pressed.connect(_remove_card.bind(slot_index))
				slot_index += 1
	for page in range(1, 6):
		var holder = get_node_or_null("ButtonHolders" + str(page))
		if holder == null:
			continue
		for btn in holder.get_children():
			if btn is BaseButton:
				btn.pressed.connect(_add_to_deck.bind(btn.name))
				var sprite = btn.get_node_or_null("TextureRect")
				if CompleteDeck.is_card_unlocked(btn.name):
					var card_resource = load("res://cards/" + btn.name + ".tres")
					btn.disabled = false
					if sprite != null and card_resource != null:
						sprite.texture = card_resource.Card_Sprite
				else:
					btn.disabled = true
					if sprite != null:
						sprite.texture = locked_texture
func _add_to_deck(button_name):
	if not CompleteDeck.is_card_unlocked(button_name):
		print(button_name, "poopoo locked")
		return
	if deck_size < 27:
		var card_resource = load("res://cards/" + button_name + ".tres")
		if card_resource == null:
			print("couldnt find card ", button_name)
			return
		if deck.count(card_resource) < 4:
			var plus_slot = str(deck_size)
			var card_node = get_node("Pantry/Button" + plus_slot + "/Card")
			card_node.texture = card_resource.Card_Sprite
			deck_size += 1
			deck.append(card_resource)
			$SlotSFX.play()
	else:
		print("Your kitchen is too big!")

func _remove_card(slot_number: int):
	if slot_number < 0 or slot_number >= deck.size():
		return
	deck.remove_at(slot_number)
	deck_size = deck.size()
	for i in range(27):
		var card_node = get_node("Pantry/Button" + str(i) + "/Card")
		if i < deck.size():
			card_node.texture = deck[i].Card_Sprite
		else:
			card_node.texture = null

func _deck_verification():
	if deck_size > 27:
		print("Your deck is too large")
	elif deck_size < 27:
		print("Your deck is too small")
	else:
		print("Your deck is the perfect size, please continue!")
		CompleteDeck.saved_array = deck.duplicate()
		$"Confirmation Button/Pan".stop()
		$"Confirmation Button/Pan".frame = 0
		$"Confirmation Button/Pan".play()
		await get_tree().create_timer(0.5).timeout
		$"Confirmation Button/Pan".stop()
		var fade_out = create_tween()
		fade_out.tween_property($MusicPlayer, "volume_db", -40.0, 0.6)
		await fade_out.finished
		get_tree().change_scene_to_file("res://gameplay.tscn")

func shift_cards_right():
	if current_page < 3:
		current_page += 1
		get_node("ButtonHolders" + str(current_page)).hide()
		get_node("ButtonHolders" + str(current_page + 1)).show()


func shift_cards_left():
	if current_page > 0:
		get_node("ButtonHolders" + str(current_page + 1)).hide()
		get_node("ButtonHolders" + str(current_page)).show()
		current_page -= 1
func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			_deck_verification()

func _on_salt_pressed():
	var salt = $Salt/Salt
	var pepper = $Pepper/AnimatedSprite2D
	if CompleteDeck.salt_on == false:
		salt.self_modulate = Color.WHITE
		pepper.self_modulate = Color.BLACK
		salt.play()
		await get_tree().create_timer(1).timeout
		salt.stop()
		CompleteDeck.salt_on = true
		print("Salt turned on: ", CompleteDeck.salt_on)
		CompleteDeck.pepper_on = false
	elif CompleteDeck.salt_on == true:
		salt.self_modulate = Color.BLACK
		CompleteDeck.salt_on = false
		
		
func _on_pepper_pressed():
	var salt = $Salt/Salt
	var pepper = $Pepper/AnimatedSprite2D
	if CompleteDeck.pepper_on == false:
		pepper.self_modulate = Color.WHITE
		salt.self_modulate = Color.BLACK
		pepper.play()
		await get_tree().create_timer(1).timeout
		pepper.stop()
		CompleteDeck.pepper_on = true
		CompleteDeck.salt_on = false
		print("cheese")
	elif CompleteDeck.pepper_on == true:
		pepper.self_modulate = Color.BLACK
		CompleteDeck.pepper_on = false
