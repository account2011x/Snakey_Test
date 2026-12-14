extends Node
# Globale Spieleinstellungen (Autoload "Settings").
# Ueberall im Spiel erreichbar, z.B. Settings.player_name
# Wird in user://settings.cfg gespeichert und beim Start geladen.

const SAVE_PATH := "user://settings.cfg"

var player_name : String = "" # leer = noch kein Name eingegeben
var snake_color : Color = Color(0.0, 0.71, 0.45)


func _ready() -> void:
	load_settings()


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "name", player_name)
	config.set_value("player", "snake_color", snake_color)
	config.save(SAVE_PATH)


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return # noch nichts gespeichert -> Standardwerte
	player_name = config.get_value("player", "name", player_name)
	snake_color = config.get_value("player", "snake_color", snake_color)
