extends Node2D
@export var heat_sprites: Array[Texture2D]
@export var egg_sprites: Array[Texture2D]
@export var messages: Array[Texture2D]
var hand_container: Node
var heat_points = 0
var rng = RandomNumberGenerator.new()
var deck_size = 20
var hand = []
var dup_hand = []
var deck = []
var saved_hand = []
var min_one_main = 0
var new_card = null
var deaths = 0
var original_position = Vector2.ZERO
var main_val = ""
var comp_val = ""
var misc_val = ""
var main_base = 0
var comp_base = 0
var misc_base = 0
var current_card = null
var main_card_data = null
var comp_card_data = null
var egg_card_data = null
var misc_card_data = null
var main_slot_filled = false
var comp_slot_filled = false
var misc_slot_filled = false
var main_locked = false
var comp_locked = false
var misc_locked = false
var this_main = false
var turns = 0
var max_turns = 6
var turn_heat_points = 0
var main_bonus = 1.0
var comp_bonus = 1.0
var misc_bonus = 1.0
var cooling_rate = 1
var amount_of_played_cards = 6
var round = -1
var zoom: Tween
var egg = 0
var is_playing = false
var devil_disabled = false
var tried = 0
var pancakes_played = 0
var score_anim
var is_scoring = false
var turn_label
@export var card_scene: PackedScene
# Called when the node enters the scene tree for the first time.
func update_heat():
	if round != 8:
		print("Heat sprites size: ", heat_sprites.size())
		if heat_points < 2:
			$HeatSprites.texture = heat_sprites[10]
		elif heat_points < 10:
			$HeatSprites.texture = heat_sprites[0]
		elif heat_points < 20:
			$HeatSprites.texture = heat_sprites[1]
		elif heat_points < 30:
			$HeatSprites.texture = heat_sprites[2]
		elif heat_points < 40:
			$HeatSprites.texture = heat_sprites[3]
		elif heat_points < 50:
			$HeatSprites.texture = heat_sprites[4]
		elif heat_points < 60:
			$HeatSprites.texture = heat_sprites[5]
		elif heat_points < 70:
			$HeatSprites.texture = heat_sprites[6]
		elif heat_points < 80:
			$HeatSprites.texture = heat_sprites[7]
		elif heat_points < 90:
			$HeatSprites.texture = heat_sprites[8]
		else:
			$HeatSprites.texture = heat_sprites[9]
	else:
		print("Heat sprites size: ", heat_sprites.size())
		if heat_points < 8:
			$HeatSprites.texture = heat_sprites[10]
		elif heat_points < 40:
			$HeatSprites.texture = heat_sprites[0]
		elif heat_points < 80:
			$HeatSprites.texture = heat_sprites[1]
		elif heat_points < 120:
			$HeatSprites.texture = heat_sprites[2]
		elif heat_points < 160:
			$HeatSprites.texture = heat_sprites[3]
		elif heat_points < 200:
			$HeatSprites.texture = heat_sprites[4]
		elif heat_points < 240:
			$HeatSprites.texture = heat_sprites[5]
		elif heat_points < 280:
			$HeatSprites.texture = heat_sprites[6]
		elif heat_points < 320:
			$HeatSprites.texture = heat_sprites[7]
		elif heat_points < 360:
			$HeatSprites.texture = heat_sprites[8]
		else:
			$HeatSprites.texture = heat_sprites[9]
		
		
func decide_max_turns():
	if CompleteDeck.salt_on == true:
		print("this")
		if round == 0:
			max_turns = 8
		elif round == 1:
			max_turns = 9
		elif round == 2:
			max_turns = 9
		elif round == 3:
			max_turns = 9
		elif round == 4:
			max_turns = 9
		elif round == 5:
			max_turns = 7
		elif round == 6:
			max_turns = 9
		elif round == 7:
			max_turns = 5
		else:
			max_turns = 25
	elif CompleteDeck.pepper_on == true:
		print("that")
		if round == 0:
			max_turns = 5
		elif round == 1:
			max_turns = 6
		elif round == 2:
			max_turns = 6
		elif round == 3:
			max_turns = 6
		elif round == 4:
			max_turns = 6
		elif round == 5:
			max_turns = 4
		elif round == 6:
			max_turns = 6
		elif round == 7:
			max_turns = 5
		else:
			max_turns = 17
	else:
		if round == 0:
			max_turns = 6
		elif round == 1:
			max_turns = 7
		elif round == 2:
			max_turns = 7
		elif round == 3:
			max_turns = 7
		elif round == 4:
			max_turns = 7
		elif round == 5:
			max_turns = 5
		elif round == 6:
			max_turns = 7
		elif round == 7:
			max_turns = 6
		else:
			max_turns = 20
func _ready() -> void:
	print("Gameplay loaded")
	print("Heat sprites size: ", heat_sprites.size())
	heat_points = 0
	hand_container = find_child("HandContainer", true, false)
	print(hand_container)
	deck = CompleteDeck.saved_array.duplicate()
	for card in deck:
		print(card, " Type: ", typeof(card))
	print(deck)
	_enter_tree()
	deck.shuffle()
	round += 1
	form_hand()
	score_anim = preload("res://score_animation.gd").new()
	add_child(score_anim)
	turn_label = Label.new()
	turn_label.position = Vector2(500, 500)
	turn_label.add_theme_font_override("font", preload("res://cards/MegamaxJonathanToo-YqOq2.ttf"))
	turn_label.add_theme_font_size_override("font_size", 18)
	turn_label.add_theme_constant_override("outline_size", 3)
	turn_label.add_theme_color_override("font_outline_color", Color.WHITE)
	var layer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	layer.add_child(turn_label)
func form_hand():
	var max_hand = 4 if egg == 7 or round == 7 else 6
	while hand.size() < max_hand and deck.size() > 0:
		var drawn = deck.pop_front()
		if drawn != null:
			hand.append(drawn)  
	saved_hand = hand.duplicate()
	display_your_hand()
	amount_of_played_cards = 0
	pass

func _start_level():
	if heat_points >= 101 and round != 8:
		print ("NEXT COOK-OFF")
		$HEATSFX.play()
		if turns <= 3:
			CompleteDeck.unlock_card("Oats")
		round += 1
		cooling_rate = 1
		if round == 8:
			cooling_rate = 4
			$Points2.text = str(404)
		if egg_sprites.size() >= round:
			$EggSlot/TextureRedt.texture = egg_sprites[round-1]
		heat_points = 0
		$HeatSprites.texture = heat_sprites[11]
		$HeatBarAnimated.visible = true
		$HeatBarAnimated.play()
		await get_tree().create_timer(2).timeout
		$HeatBarAnimated.visible = false
		$Points.text = str(0)
		update_heat()
		turns = 0
		decide_max_turns()
		if egg_card_data != null:
			deck.append(egg_card_data)
			egg_card_data = null
		egg = 0
		$EggSlotPlayer/TextureRemt.texture = null
		if round == 2:
			CompleteDeck.unlock_card("Soft Boiled Eggs")
		if round == 3:
			CompleteDeck.unlock_card("Hard Boiled Eggs")
		if round == 4:
			CompleteDeck.unlock_card("Sunny Side Up")
		if round == 5:
			CompleteDeck.unlock_card("Omelette")
			CompleteDeck.unlock_card("Muffin")
		if round == 6:
			CompleteDeck.unlock_card("Scrambled Eggs")
		if round == 7:
			CompleteDeck.unlock_card("Deviled Eggs")
		if round == 8:
			CompleteDeck.unlock_card("Poached Eggs")
	elif round == 1:
		if egg_sprites.size() > 0:
			$EggSlot/TextureRedt.texture = egg_sprites[0]
	elif round == 8 and heat_points >= 404:
		cooling_rate = 0
		print ("NEXT COOK-OFF")
		$OHEATSFX.play()
		if turns <= 3:
			CompleteDeck.unlock_card("Oats")
		$HeatSprites.texture = heat_sprites[11]
		$HeatBarAnimated.visible = true
		$HeatBarAnimated.play()
		await get_tree().create_timer(2).timeout
		$HeatBarAnimated.visible = false
		CompleteDeck.unlock_card("Eggs Benedict")
		round = 0
		print("You died")
		pancakes_played = 0
		deck.clear()
		hand.clear()
		$Blur.show()
		$Blur.move_to_front()
		$Messages2.show()
		$Messages2.move_to_front()
		$Replay.show()
		$Replay.move_to_front()
func _enter_tree() -> void:
	var music = find_child("MusicPlayer", true, false)
	if music != null:
		music.volume_db = -40.0
		music.play()
		var fade_in = create_tween()
		fade_in.tween_property(music, "volume_db", -5.0, 1.0)



func _process(delta):
	if heat_points  > 0 and not is_scoring:
		heat_points = max(heat_points - cooling_rate * delta, 0)
		update_heat()
		print(heat_points, "x")
	var music = find_child("MusicPlayer", true, false)
	if music != null:
		var heat_factor = clampf(heat_points / 100.0, 0.0, 1.0)
		var target_pitch = lerpf(1.0, 1.12, heat_factor)
		create_tween().tween_property(music, "pitch_scale", target_pitch, 0.25)
	var scene = get_tree().current_scene
	if scene != null:
		var points_label = scene.find_child("Points", true, false)
		if points_label != null:
			points_label.text = str(int(floor(heat_points)))
	if $poopoo!= null and max_turns != null and turns != null:
		$poopoo.text = str("Turns Left: " + str(max_turns - turns))
func display_your_hand():
	if card_scene == null:
		print("no scene")
		return
	for c in dup_hand:
		if is_instance_valid(c):
			c.queue_free()
	dup_hand.clear()
	for i in range(hand.size()):
		if hand[i] == null:
			print("error: nothing present.")
			continue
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
	if main_card_data == null:
		return
	hand.append(main_card_data)
	new_card = card_scene.instantiate()
	new_card.gameplay = self
	new_card.i = dup_hand.size()
	new_card.data = hand[hand.size()-1]
	dup_hand.append(new_card)
	get_tree().current_scene.add_child(new_card)
	for i in range(dup_hand.size()):
		var c = dup_hand[i]
		c.i = i
		c.original_position = Vector2(400 + float(i) * 160,800)
		c.position = c.original_position
		
func redo_card():
	if comp_card_data == null:
		return
	hand.append(comp_card_data)
	new_card = card_scene.instantiate()
	new_card.gameplay = self
	new_card.i = dup_hand.size()
	new_card.data = hand[hand.size()-1]
	dup_hand.append(new_card)
	get_tree().current_scene.add_child(new_card)
	for i in range(dup_hand.size()):
		var c = dup_hand[i]
		c.i = i
		c.original_position = Vector2(400 + float(i) * 160,800)
		c.position = c.original_position
		
func reforge_card():
	if misc_card_data == null:
		return
	hand.append(misc_card_data)
	new_card = card_scene.instantiate()
	new_card.gameplay = self
	new_card.i = dup_hand.size()
	new_card.data = hand[hand.size()-1]
	dup_hand.append(new_card)
	get_tree().current_scene.add_child(new_card)
	for i in range(dup_hand.size()):
		var c = dup_hand[i]
		c.i = i
		c.original_position = Vector2(400 + float(i) * 160,800)
		c.position = c.original_position
		
func _play_cards() -> void:
	if is_playing == true:
		return
	is_playing = true
	if min_one_main > 0:
		print("egg")
		print("gg " , misc_base)
		$Bell.stop()
		$Bell.frame = 0
		$BellSFX.play()
		$Bell.play()
		await get_tree().create_timer(0.75).timeout
		$Bell.stop()
		check_for_mainslot()
		check_for_cslot()
		check_for_mslot()
		apply_round_rules()
		turn_heat_points = main_base + comp_base + misc_base
		print("EAAAAT:", turn_heat_points)
		turn_heat_points = turn_heat_points * main_bonus * misc_bonus * comp_bonus
		is_scoring = true
		await score_anim.play([
			{"node": $EmptySpaceMain/TextureRect, "active": main_card_data != null or main_base != 0, "base": main_base, "bonus": main_bonus},
			{"node": $EmptySpaceComp/TextureRent, "active": comp_card_data != null or comp_base != 0, "base": comp_base, "bonus": comp_bonus},
			{"node": $EmptySpaceMisc/TextureRext, "active": misc_card_data != null or misc_base != 0, "base": misc_base, "bonus": misc_bonus},
		], turn_heat_points, $Points.get_global_rect().get_center(), $CardPlaceSFX)
		is_scoring = false
		heat_points += turn_heat_points
		$Points.text = str(int(floor(heat_points)))
		if turn_heat_points >= 40:
			camera_shake(18.0, 0.35)
			zoom_in(1.07, 0.25)
			CompleteDeck.unlock_card("Cheese")
		elif turn_heat_points >= 20:
			camera_shake(8.0, 0.2)
			zoom_in(1.04, 0.18)
		print("HEEEEEEAAAAT:", turn_heat_points, " ", round)
		if main_card_data != null:
			deck.append(main_card_data)
		if comp_card_data != null:
			deck.append(comp_card_data)
		if misc_card_data != null:
			deck.append(misc_card_data)
		if misc_card_data != null and comp_card_data != null and main_card_data != null:
			if main_card_data.Card_Name == "Bread" and comp_card_data.Card_Name == "Ketchup" and misc_card_data.Card_Name == "Sausage":
				CompleteDeck.unlock_card("Bacon")
			elif main_card_data.Card_Name == "Sausage" and comp_card_data.Card_Name == "Ketchup" and misc_card_data.Card_Name == "Bread":
				CompleteDeck.unlock_card("Bacon")
		if main_card_data != null:
			if main_card_data.Card_Name == "Pancakes":
				pancakes_played += 1
				print("ONE UP: ", pancakes_played)
		if misc_card_data != null:
			if misc_card_data.Card_Name == "Pancakes":
				pancakes_played += 1
				print("ONE UP: ", pancakes_played)
		if pancakes_played >= 10:
			CompleteDeck.unlock_card("Waffles")
		if main_card_data != null and misc_card_data != null:
			if (main_card_data.Card_Name == "Pancakes" and misc_card_data.Card_Name == "Bread") or (main_card_data.Card_Name == "Pancakes" and misc_card_data.Card_Name == "Waffles") or (main_card_data.Card_Name == "Bread" and misc_card_data.Card_Name == "Pancakes") or (main_card_data.Card_Name == "Bread" and misc_card_data.Card_Name == "Waffles") or (main_card_data.Card_Name == "Waffles" and misc_card_data.Card_Name == "Pancakes") or (main_card_data.Card_Name == "Waffles" and misc_card_data.Card_Name == "Bread"):
					CompleteDeck.unlock_card("Butter")
		if comp_card_data != null:
			if comp_card_data.Card_Name == "Jam":
				if misc_card_data != null:
					if misc_card_data.Card_SubType == "Spread" or misc_card_data.Card_Name == "Ketchup":
						CompleteDeck.unlock_card("Syrup")
		if misc_card_data != null:
			if misc_card_data.Card_Name == "Jam":
				if comp_card_data != null:
					if comp_card_data.Card_SubType == "Spread" or comp_card_data.Card_Name == "Ketchup":
						CompleteDeck.unlock_card("Syrup")
		main_clear()
		comp_clear()
		misc_clear()
		update_heat()
		turn_heat_points = 0
		deck.shuffle()
		turns += 1
		if round == 5 or egg == 5:
			for card_data in hand:
				if card_data != null:
					deck.append(card_data)
			deck.shuffle()
			for card in dup_hand:
				if is_instance_valid(card):
					card.queue_free()
			hand.clear()
			dup_hand.clear()
		form_hand()
		await _start_level()
		is_playing = false
		devil_disabled = false
		tried = randi_range(1, 3)
	else:
		print("YUCKY!")
		var bell_anim = find_child("Bell", true, false)
		if bell_anim != null:
			bell_anim.stop()
			$BellBadSFX.play()
			bell_anim.frame = 0
			bell_anim.play()
			await get_tree().create_timer(0.75).timeout
			$Bell.stop()
		turn_heat_points = 0
		heat_points += turn_heat_points
		$Points.text = str(int(floor(heat_points)))
		if heat_points < 0:
			heat_points = 0
		if main_card_data != null:
			deck.append(main_card_data)
		if comp_card_data != null:
			deck.append(comp_card_data)
		if misc_card_data != null:
			deck.append(misc_card_data)
		update_heat()
		main_clear()
		comp_clear()
		misc_clear()
		turn_heat_points = 0
		turns += 1
		deck.shuffle()
		form_hand()
		is_playing = false
		devil_disabled = false
		tried = 0
		main_locked = false
		comp_locked = false
		misc_locked = false
	if turns >= max_turns:
		round = 0
		print("You died")
		pancakes_played = 0
		deck.clear()
		hand.clear()
		$Blur.show()
		$Blur.move_to_front()
		$Messages.show()
		$Messages.move_to_front()
		$Replay.show()
		$Replay.move_to_front()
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
	if is_playing:
		return
	if round == 6 or egg == 6:
		if tried == 2:
			$SlotNotWorkSFX.play()
			return
	var selected = current_card
	if selected != null and is_instance_valid(selected) and $EmptySpaceMain/TextureRect.texture == null:
		if selected.data.Card_Type != "Main":
			$SlotNotWorkSFX.play()
			return
		if selected.data.Card_Type == "Main":
			main_card_data = selected.data
			main_val = selected.value
			main_base = main_card_data.Card_Base
			main_bonus = main_card_data.Card_Bonus
			print("Main val =", main_val)
			print(typeof(main_bonus), "zzz")
			print(main_card_data.Card_Name)
			amount_of_played_cards += 1
			min_one_main += 1
			$EmptySpaceMain/TextureRect.texture = main_card_data.Card_Sprite
			remove_card(selected)
			zoom_in()
			$CardPlaceSFX.play()

	else:
		if selected != null and is_instance_valid(selected) and selected.data != null:
			if selected.data.Card_Type != "Main":
				$SlotNotWorkSFX.play()
				return
		if $EmptySpaceMain/TextureRect.texture != null:
			readd_card()
			main_clear()
			if selected != null and is_instance_valid(selected):
				if selected.data.Card_Type == "Main":
					main_card_data = selected.data
					main_base = main_card_data.Card_Base
					main_val = selected.value
					amount_of_played_cards += 1
					main_bonus = main_card_data.Card_Bonus
					print("Main val =", main_val)
					print(main_card_data.Card_Name)
					min_one_main += 1
					$EmptySpaceMain/TextureRect.texture = main_card_data.Card_Sprite
					remove_card(selected)
					zoom_in()
					$CardPlaceSFX.play()
				
func _on_empty_space_comp_pressed() -> void:
	if is_playing:
		return
	print("comcurrent_card = ", current_card)
	if round == 6 or egg == 6:
		if tried == 3:
			$SlotNotWorkSFX.play()
			return
	var selected = current_card
	if $EmptySpaceComp/TextureRent.texture == null:
		if selected == null or not is_instance_valid(selected):
			return
		if selected.data == null:
			print("Selected card has no data!")
			return	
		if selected.data.Card_Type == "Comp":
			comp_card_data = selected.data
			comp_base = comp_card_data.Card_Base
			comp_val = selected.value
			comp_bonus = comp_card_data.Card_Bonus
			amount_of_played_cards += 1
			print(typeof(comp_bonus), "ooo")
			print("Cval =", comp_val)
			$EmptySpaceComp/TextureRent.texture = comp_card_data.Card_Sprite
			remove_card(selected)
			zoom_in()
			$CardPlaceSFX.play()
		else:
			$SlotNotWorkSFX.play()

	else:
		if selected != null and is_instance_valid(selected) and selected.data != null:
			if selected.data.Card_Type != "Comp":
				$SlotNotWorkSFX.play()
				return
		redo_card()
		comp_clear()
		if selected != null and is_instance_valid(selected) and selected.data != null:
			if selected.data.Card_Type == "Comp":
				comp_card_data = selected.data
				comp_base = comp_card_data.Card_Base
				comp_val = selected.value
				comp_bonus = comp_card_data.Card_Bonus
				amount_of_played_cards += 1
				print("Cval =", comp_val)
				$EmptySpaceComp/TextureRent.texture = comp_card_data.Card_Sprite
				remove_card(selected)
				zoom_in()
				$CardPlaceSFX.play()

func _on_empty_space_misc_pressed() -> void:
	if is_playing:
		return
	if round == 6 or egg == 6:
		if tried == 1:
			$SlotNotWorkSFX.play()
			return
	var selected = current_card
	if selected != null and is_instance_valid(selected) and $EmptySpaceMisc/TextureRext.texture == null:
		if selected.data.Card_Type != "Egg":
			misc_card_data = selected.data
			misc_base = misc_card_data.Card_Base
			misc_val = selected.value
			misc_bonus = misc_card_data.Card_Bonus
			print(typeof(misc_bonus))
			print("mval =", misc_val, "ppp")
			amount_of_played_cards += 1
			$EmptySpaceMisc/TextureRext.texture = misc_card_data.Card_Sprite
			if selected.data.Card_Type == "Main":
				min_one_main += 1
				this_main = true
			else:
				this_main = false
			remove_card(selected)
			zoom_in()
			$CardPlaceSFX.play()
	elif $EmptySpaceMisc/TextureRext.texture != null:
		misc_clear(true)
		if selected != null and is_instance_valid(selected):
			if selected.data.Card_Type != "Egg":
				misc_card_data = selected.data
				misc_base = misc_card_data.Card_Base
				misc_val = selected.value
				misc_bonus = misc_card_data.Card_Bonus
				amount_of_played_cards += 1
				print("mval =", misc_val)
				$EmptySpaceMisc/TextureRext.texture = misc_card_data.Card_Sprite
				if selected.data.Card_Type == "Main":
					min_one_main += 1
					this_main = true
				remove_card(selected)
				zoom_in()
				$CardPlaceSFX.play()

func main_clear():
	if main_card_data != null:
		min_one_main -= 1
	amount_of_played_cards -= 1
	$EmptySpaceMain/TextureRect.texture = null
	main_card_data = null
	main_val = ""
	main_base = 0
	main_bonus = 1
	
func comp_clear():
	$EmptySpaceComp/TextureRent.texture = null
	comp_card_data = null
	comp_val = ""
	comp_base = 0
	amount_of_played_cards -= 1
	comp_bonus = 1
	
func misc_clear(return_to_hand: bool = false):
	amount_of_played_cards -= 1
	if this_main == true:
		min_one_main -= 1
	if return_to_hand:
		reforge_card()
	$EmptySpaceMisc/TextureRext.texture = null
	misc_card_data = null
	misc_val = ""
	misc_base = 0
	misc_bonus = 1
	this_main = false

func check_for_cslot():
	if comp_card_data == null:
		return
	if comp_card_data.Card_Name == "Ketchup":
		if main_card_data != null:
			if main_card_data.Card_Name == "Sausage" or main_card_data.Card_Name == "Bread":
				comp_base = 0
				comp_bonus = 2
		if misc_card_data != null:
			if misc_card_data.Card_Name == "Sausage" or misc_card_data.Card_Name == "Bread":
				comp_base = 0
				comp_bonus = 2
	if comp_card_data.Card_Name == "Cheese":
		if main_card_data != null:
			if main_card_data.Card_SubType == "Savoury":
				comp_bonus += 0.5
		elif misc_card_data != null:
			if misc_card_data.Card_SubType == "Savoury":
				comp_bonus += 1.5
	if comp_card_data.Card_Name == "Smoothie":
		if main_card_data != null:
			if main_card_data.Card_SubType == "Savoury":
				comp_bonus = 0.5
		if misc_card_data != null:
			if misc_card_data.Card_SubType == "Savoury":
				comp_bonus = 0.5
	if comp_card_data.Card_Name == "Jam":
		if main_card_data != null:
			if main_base > 0 and main_base % 2 == 0:
				comp_bonus = 1.5
		if misc_card_data != null:
			if misc_base > 0 and misc_base % 2 == 0:
				comp_bonus = 1.5
	if comp_card_data.Card_Name == "Bacon":
		if round != 8:
			comp_base += floori(heat_points/5)
		elif round == 8:
			comp_base += floori(heat_points/20)
	if comp_card_data.Card_Name == "Butter":
			if misc_card_data != null:
				if misc_card_data.Card_SubType == "Spread":
					misc_bonus += 1
	if comp_card_data.Card_Name == "Syrup":
		if misc_card_data != null:
			if misc_card_data.Card_Name == "Oats" or misc_card_data.Card_Name == "Pancakes" or misc_card_data.Card_Name == "Waffles":
				comp_base = 10
		if main_card_data != null:
			if main_card_data.Card_Name == "Oats" or main_card_data.Card_Name == "Pancakes" or main_card_data.Card_Name == "Waffles":
				comp_base = 10
	if round == 3 or egg == 3:
		if comp_card_data.Card_SubType == "Side":
			comp_base += 6
		elif comp_card_data.Card_Name == "Ketchup":
			comp_base -= 2
		else:
			comp_base -= 8

func check_for_mslot():
	if misc_card_data == null:
		return
	if misc_card_data.Card_Name == "Muffin":
		if egg_card_data != null:
			if main_card_data != null:
				misc_bonus = 1.5
	if misc_card_data.Card_Name == "Bread":
		if round != 8:
			if heat_points > 40:
					misc_base = 8
			if heat_points > 70:
					misc_base = -4
		else:
			if heat_points > 160:
					misc_base = 8
			if heat_points > 280:
					misc_base = -4
	if misc_card_data.Card_Name == "Cheese":
		if main_card_data != null:
			if main_card_data.Card_SubType == "Savoury":
				misc_bonus += 0.5
	if misc_card_data.Card_Name == "Ketchup":
		if main_card_data != null:
			if main_card_data.Card_Name == "Sausage" or main_card_data.Card_Name == "Bread":
				misc_base = 0
				misc_bonus = 2
	if misc_card_data.Card_Name == "Fruit":
		if comp_card_data != null:
			misc_base = 0
	if misc_card_data.Card_Name == "Smoothie":
		if main_card_data != null:
			if main_card_data.Card_SubType == "Savoury":
				misc_bonus = 0.5
	if misc_card_data.Card_Name == "Jam":
		if main_card_data != null:
			if main_base > 0 and main_base % 2 == 0:
				misc_bonus = 1.5
	if misc_card_data.Card_Name == "Cereal":
		if comp_card_data != null:
			if comp_card_data.Card_Name == "Milk":
				misc_base = 20
	if misc_card_data.Card_Name == "Pancakes":
		if comp_card_data != null:
			if comp_card_data.Card_SubType == "Spread":
				misc_base = 12
	if misc_card_data.Card_Name == "Bacon":
		misc_base += floori(heat_points/5)
	elif round == 8:
			misc_base += floori(heat_points/20)
	if misc_card_data.Card_Name == "Waffles":
			if comp_card_data != null:
				if comp_card_data.Card_SubType == "Spread":
					misc_base = 16
	if misc_card_data.Card_Name == "Butter":
		if comp_card_data != null:
			if comp_card_data.Card_SubType == "Spread":
				comp_bonus += 1
	if misc_card_data.Card_Name == "Oats":
			if comp_card_data != null:
				if comp_card_data.Card_Name == "Syrup" or comp_card_data.Card_Name == "Milk":
					misc_base = 12
	if misc_card_data.Card_Name == "Syrup":
		if main_card_data != null:
			if main_card_data.Card_Name == "Oats" or main_card_data.Card_Name == "Pancakes" or main_card_data.Card_Name == "Waffles":
				misc_base = 10
	if misc_card_data.Card_Name == "Fruit":
			misc_base -= floori(heat_points/5)
	if(round == 1 or egg == 1)and main_card_data == null and heat_points > 60:
		misc_bonus = misc_bonus * 2
	if(round == 1 or egg == 1)and main_card_data == null and heat_points < 50:
		misc_bonus = misc_bonus * 0.5
	if(round == 2 or egg == 2)and main_card_data == null and heat_points < 60:
		misc_bonus = misc_bonus * 2
	if(round == 2 or egg==2)and main_card_data == null and heat_points > 50:
		misc_bonus = misc_bonus * 0.5
		comp_bonus = 2
	if(round == 3 or egg == 3)and misc_card_data.Card_SubType == "Side":
		misc_base += 6
	elif round == 3  or egg == 3:
		misc_base -= 8
	elif(round == 3  or egg == 3)and misc_card_data.Card_Name == "Ketchup":
		misc_base -= 2
func check_for_mainslot():
	if main_card_data != null:
		if main_card_data.Card_Name == "Muffin":
			if egg_card_data != null:
				if misc_card_data != null:
					main_bonus = 1.5
		if main_card_data.Card_Name == "Bread":
			if round != 8:
				if heat_points > 40:
					main_base = 8
				if heat_points > 70:
					main_base = -4
			else:
				if heat_points > 160:
						main_base = 8
				if heat_points > 280:
						main_base = -4
		if main_card_data.Card_Name == "Fruit":
			if comp_card_data != null:
				main_base = 0
			elif misc_card_data != null:
				if misc_card_data.Card_Type == "Comp":
					main_base = 0
		if main_card_data.Card_Name == "Cereal":
			if comp_card_data != null:
				if comp_card_data.Card_Name == "Milk":
					main_base = 20
			elif misc_card_data != null:
					if misc_card_data.Card_Name == "Milk":
						main_base = 20
		if main_card_data.Card_Name == "Pancakes":
			if comp_card_data != null:
				if comp_card_data.Card_SubType == "Spread":
					main_base = 12
			elif misc_card_data != null:
				if misc_card_data.Card_SubType == "Spread":
					main_base = 12
		if main_card_data.Card_Name == "Waffles":
			if comp_card_data != null:
				if comp_card_data.Card_SubType == "Spread":
					main_base = 16
			elif misc_card_data != null:
				if misc_card_data.Card_SubType == "Spread":
					main_base = 16
		if main_card_data.Card_Name == "Oats":
			if comp_card_data != null:
				if comp_card_data.Card_Name == "Syrup" or comp_card_data.Card_Name == "Milk":
					main_base = 12
			if misc_card_data != null:
				if misc_card_data.Card_Name == "Syrup" or misc_card_data.Card_Name == "Milk":
					main_base = 12
		if main_card_data.Card_Name == "Fruit":
			if round != 8:
				main_base -= floori(heat_points/5)
			else:
				main_base -= floori(heat_points/20)
	if(round == 1  or egg == 1)and main_card_data != null and heat_points < 50 and round != 8:
		main_bonus = main_bonus * 0.5
	elif round == 8 and (round == 1  or egg == 1)and main_card_data != null and heat_points < 200:
		main_bonus = main_bonus * 0.5
	if(round == 1 or egg == 1)and main_card_data != null and heat_points > 60 and round != 8:
		main_bonus = main_bonus * 2
	elif round == 8 and (round == 1  or egg == 1)and main_card_data != null and heat_points > 240:
		main_bonus = main_bonus * 2
	if(round == 2 or egg == 2)and main_card_data != null and heat_points < 50 and round != 8:
		main_bonus = main_bonus * 2
	elif round == 8 and (round == 2  or egg == 2)and main_card_data != null and heat_points < 200:
		main_bonus = main_bonus * 2
	if(round == 2 or egg==2) and main_card_data != null and heat_points > 60 and round != 8:
		main_bonus = main_bonus * 0.5
	elif round == 8 and (round == 2  or egg == 2)and main_card_data != null and heat_points > 240:
		main_bonus = main_bonus * 0.5
func apply_round_rules():
	if(round == 4 or egg == 4)and main_card_data != null:
		if main_card_data.Card_SubType != "Savoury":
			main_base = 2
	if(round == 4 or egg == 4)and misc_card_data != null:
		if misc_card_data.Card_SubType != "Savoury":
			misc_base = 2
	if(round == 4 or egg == 4) and main_card_data != null:
		if main_card_data.Card_SubType == "Savoury":
			main_base += 4
	if(round == 4 or egg == 4)and misc_card_data != null:
		if  misc_card_data.Card_SubType == "Savoury":
			misc_base += 4
	if (round == 6 or egg == 6):
		if min_one_main >= 1:
			if misc_card_data == null:
				misc_base = 6
			if main_card_data == null:
				main_base = 6
			if comp_card_data == null:
				main_base = 6


func _on_replay_pressed() -> void:
	if is_playing:
		return
	$Replay/AnimR.stop()
	$Replay/AnimR.frame = 0
	$ReplaySFX.play()
	$Replay/AnimR.play()
	await get_tree().create_timer(0.25).timeout
	$Replay/AnimR.stop()
	$Messages.hide()
	$Messages2.hide()
	get_tree().change_scene_to_file("res://node_2d.tscn")
	CompleteDeck.unlock_card("Croissant")
	deaths += 1

	
func _on_egg_slot_player_pressed() -> void:
	var selected = current_card
	if selected != null and is_instance_valid(selected) and $EggSlotPlayer/TextureRemt.texture == null:
		if selected.data.Card_Type == "Egg":
			egg = selected.data.Card_Base
			egg_card_data = selected.data
			$EggSlotPlayer/TextureRemt.texture = egg_card_data.Card_Sprite
			remove_card(selected)
			zoom_in()
			$CardPlaceSFX.play()
		else:
			$SlotNotWorkSFX.play()

		
func zoom_in(depth: float = 1.03, duration: float = 0.15):
	if zoom != null and zoom.is_valid():
		zoom.kill()
	zoom = create_tween()
	zoom.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	zoom.tween_property($Camera2D, "zoom", Vector2(depth, depth), duration * 0.4)
	zoom.tween_property($Camera2D, "zoom", Vector2.ONE, duration * 0.6)

func _input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo:
		if get_tree().current_scene.name != "Gameplay":
			return
		if event.keycode == KEY_SPACE:
			get_viewport().set_input_as_handled()	
			_play_cards()
			
func camera_shake(intensity: float = 12.0, duration: float = 0.25):
	if not has_node("Camera2D"):
		return
	var shake_tween = create_tween()
	var steps = turn_heat_points/7.5
	var cam = $Camera2D
	var base = cam.offset
	var step_time = duration / float(steps)
	for i in range(steps):
		var current_power = intensity * (1.0 - (float(i) / float(steps)))
		var offset = base + Vector2(rng.randf_range(-current_power, current_power), rng.randf_range(-current_power, current_power))
		shake_tween.tween_property(cam, "offset", offset, step_time)
		shake_tween.tween_property(cam, "offset", base, step_time)
	
