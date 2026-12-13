extends Node
var salt_on = false
var pepper_on = false
const SAVE_PATH = "user://unlocked_cards.save"
# Shared deck passed from Deckbuilder to Gameplay
var saved_array = []
# Persistent unlocked cards
var unlocked_cards: Array[String] = ["Bread", "Sausage", "Jam", "Pancakes", "Cereal", "Milk", "Fruit", "Ketchup", "Smoothie"]
func _ready():
	load_unlocks()
func is_card_unlocked(card_name: String) -> bool:
	return unlocked_cards.has(card_name)

func unlock_card(card_name: String) -> void:
	if not unlocked_cards.has(card_name):
		unlocked_cards.append(card_name)
		save_unlocks()
		print("YAY YOU UNLOCKED: ", card_name)
func save_unlocks() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_var(unlocked_cards)
		file.close()
func load_unlocks() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		if file != null:
			var loaded_data = file.get_var()
			if loaded_data is Array:
				unlocked_cards.assign(loaded_data)
			file.close()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			reset_unlocks()
			get_tree().reload_current_scene()

func reset_unlocks():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	unlocked_cards =  ["Bread", "Sausage", "Jam", "Pancakes", "Cereal", "Milk", "Fruit", "Ketchup", "Smoothie"]
