extends Control
# Startmenue: Spielername und Schlangenfarbe einstellen.

const PRESET_COLORS := [
	Color(0.0, 0.71, 0.45),  # Gruen (Original)
	Color(0.95, 0.3, 0.3),   # Rot
	Color(0.25, 0.55, 1.0),  # Blau
	Color(1.0, 0.8, 0.1),    # Gelb
	Color(0.7, 0.35, 0.95),  # Lila
]

@onready var name_edit : LineEdit = %NameEdit
@onready var preset_box : HBoxContainer = %PresetBox

var selected_color : Color
var color_buttons : Array[Button] = []


func _ready() -> void:
	# gespeicherte Werte ins Menue uebernehmen
	# eigener Name bleibt gespeichert, der alte Platzhalter "Spieler" nicht
	if Settings.player_name != "Spieler":
		name_edit.text = Settings.player_name

	# ein Button pro Farbe
	for c in PRESET_COLORS:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(56, 56)
		btn.focus_mode = Control.FOCUS_NONE
		btn.pressed.connect(_on_color_selected.bind(c))
		preset_box.add_child(btn)
		color_buttons.append(btn)

	# gespeicherte Farbe auswaehlen; ist sie keine der 5 Farben, die erste nehmen
	var start_color : Color = PRESET_COLORS[0]
	for c in PRESET_COLORS:
		if c.is_equal_approx(Settings.snake_color):
			start_color = c
	_on_color_selected(start_color)
	name_edit.grab_focus()


func _on_color_selected(c: Color) -> void:
	selected_color = c
	# alle Buttons neu zeichnen: der ausgewaehlte bekommt einen weissen Rahmen
	for i in color_buttons.size():
		var style := StyleBoxFlat.new()
		style.bg_color = PRESET_COLORS[i]
		style.set_corner_radius_all(10)
		if PRESET_COLORS[i] == c:
			style.border_color = Color.WHITE
			style.set_border_width_all(4)
		for state in ["normal", "hover", "pressed"]:
			color_buttons[i].add_theme_stylebox_override(state, style)


func _on_start_button_pressed() -> void:
	var player := name_edit.text.strip_edges()
	Settings.player_name = player # leer erlaubt, im Spiel steht dann "Spieler"
	Settings.snake_color = selected_color
	Settings.save_settings()
	get_tree().change_scene_to_file("res://scenes/level_select.tscn")


# Enter im Namensfeld startet auch das Spiel
func _on_name_edit_text_submitted(_t: String) -> void:
	_on_start_button_pressed()
