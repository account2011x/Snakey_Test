extends Control
# Levelauswahl: kommt nach dem Startmenue (Name + Farbe).
# Neue Level einfach unten in LEVELS eintragen, die Buttons entstehen automatisch.

const LEVELS := [
	{"name": "LEVEL 1", "scene": "res://scenes/level.tscn", "unlocked": true},
	{"name": "LEVEL 2", "scene": "res://scenes/level_2.tscn", "unlocked": false},
]

@onready var level_list : VBoxContainer = %LevelList
@onready var greeting : Label = %Greeting


func _ready() -> void:
	var player : String = Settings.player_name if Settings.player_name != "" else "Spieler"
	greeting.text = "Hallo " + player + "!"

	for level in LEVELS:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 56)
		btn.add_theme_font_override("font", preload("res://assets/MaldiniBold.ttf"))
		btn.add_theme_font_size_override("font_size", 28)
		if level["unlocked"]:
			btn.text = level["name"]
			btn.pressed.connect(_on_level_pressed.bind(level["scene"]))
		else:
			btn.text = level["name"] + "  (bald)"
			btn.disabled = true
		level_list.add_child(btn)


func _on_level_pressed(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)


func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/start_menu.tscn")
