extends Node2D
const FONT = preload("res://cards/MegamaxJonathanToo-YqOq2.ttf")
var speed = 2
var pitch = 1.0
var points = 0.0
var mult = 1.0
var base_counter = null
var x_counter = null
var mult_counter = null
var big_number = null

func play(cards, total, score_position, sound):
	print("score anim")
	z_index = 100
	pitch = 1.0
	points = 0.0
	mult = 1.0
	var middle = 0.0
	var top = INF
	for card in cards:
		var box = card["node"].get_global_rect()
		middle += box.get_center().x / cards.size()
		top = min(top, box.position.y)
	var spot = Vector2(middle, top - 130)
	base_counter = label("0", 60, Color("3fa9ff"), spot + Vector2(-120, 0))
	x_counter = label("X", 40, Color.WHITE, spot)
	mult_counter = label("1", 60, Color("ff4d4d"), spot + Vector2(120, 0))

	for card in cards:
		if card["active"] == true:
			if card["base"] != 0 or card["bonus"] == 1:
				points += card["base"]
				base_counter.text = num(points)
				if card["base"] >= 0:
					hit(card["node"], "+" + num(card["base"]), Color("3fa9ff"), base_counter, sound)
				else:
					hit(card["node"], num(card["base"]), Color("b48cff"), base_counter, sound)
				await get_tree().create_timer(0.45 / speed).timeout

	for card in cards:
		if card["bonus"] != 1:
			mult *= card["bonus"]
			mult_counter.text = num(mult)
			if card["bonus"] > 1:
				hit(card["node"], "x" + num(card["bonus"]), Color("ff4d4d"), mult_counter, sound)
			else:
				hit(card["node"], "x" + num(card["bonus"]), Color("b48cff"), mult_counter, sound)
			await get_tree().create_timer(0.5 / speed).timeout

	await get_tree().create_timer(0.25 / speed).timeout
	base_counter.queue_free()
	x_counter.queue_free()
	mult_counter.queue_free()

	print("TOTAL:", total)
	big_number = label(str(int(floor(total + 0.0001))), 96, Color("ffd23f"), spot)
	tween(big_number, "scale", Vector2.ONE, 0.25, Vector2(2.5, 2.5))
	beep(sound)
	await get_tree().create_timer(0.6 / speed).timeout
	tween(big_number, "scale", Vector2(0.4, 0.4), 0.35)
	await tween(big_number, "global_position", score_position - big_number.size / 2, 0.35).set_ease(Tween.EASE_IN).finished
	big_number.queue_free()
	if sound != null:
		sound.pitch_scale = 1.0

func hit(card, words, color, counter, sound):
	card.pivot_offset = card.size / 2
	tween(card, "scale", card.scale, 0.25, card.scale * 1.3)
	tween(card, "rotation", card.rotation, 0.25, card.rotation + randf_range(-0.17, 0.17))
	tween(counter, "scale", Vector2.ONE, 0.18, Vector2(1.5, 1.5))
	var number = label(words, 64, color, card.get_global_rect().get_center())
	tween(number, "scale", Vector2.ONE, 0.2, Vector2(0.3, 0.3))
	tween(number, "position:y", number.position.y - 70, 0.6)
	tween(number, "modulate:a", 0.0, 0.6).set_ease(Tween.EASE_IN)
	get_tree().create_timer(0.6 / speed).timeout.connect(number.queue_free)
	beep(sound)

func tween(node, property, end, time, start = null):
	if start != null:
		node.set_indexed(property, start)
	var t = node.create_tween().tween_property(node, property, end, time / speed)
	t.set_trans(Tween.TRANS_BACK)
	t.set_ease(Tween.EASE_OUT)
	return t

func beep(sound):
	if sound != null:
		sound.pitch_scale = pitch
		sound.play()
	pitch += 0.12

func label(words, size, color, center):
	var new_label = Label.new()
	var settings = LabelSettings.new()
	settings.font = FONT
	settings.font_size = size
	settings.font_color = color
	settings.outline_size = 14
	settings.outline_color = Color.BLACK
	new_label.label_settings = settings
	new_label.text = words
	new_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	new_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	new_label.size = Vector2(220, 110)
	new_label.pivot_offset = new_label.size / 2
	add_child(new_label)
	new_label.global_position = center - new_label.size / 2
	return new_label

func num(value):
	if is_equal_approx(value, round(value)):
		return str(int(round(value)))
	return str(snapped(value, 0.01))
