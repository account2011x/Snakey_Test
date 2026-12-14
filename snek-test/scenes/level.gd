extends Node2D

@export var snake_scene : PackedScene


# game var
var score : int
var game_started : bool = false
# grid var
var cells : int = 20
var cell_size : int = 50

# food var
var food_pos : Vector2
var regen_food : bool = true

# snake var
var old_data : Array
var snake_data : Array
var snake : Array
var segment_style : StyleBoxFlat # Aussehen der Segmente in der gewaehlten Farbe

# movement var
var start_pos = Vector2(9, 9)
var up = Vector2(0, -1)
var down = Vector2(0, 1)
var left = Vector2(-1, 0)
var right = Vector2(1, 0)
var direction : Vector2
var can_move : bool

# Called when the node enters the scene tree for the first time.
func _ready():
	new_game()

# starting/ending games
func new_game():
	get_tree().paused = false
	get_tree().call_group("segments", "queue_free")
	$GameOverMenu.hide()
	score = 0
	update_score_label()
	segment_style = null # Farbe beim naechsten Segment neu aus den Einstellungen holen
	direction = up
	can_move = true
	generate_snake()
	move_food()

func start_game():
	game_started = true
	$MoveTimer.start()

func end_game():
	$GameOverMenu.show()
	$MoveTimer.stop()
	game_started = false
	get_tree().paused = true

func _on_game_over_menu_restart() -> void:
	new_game()

func _on_game_over_menu_back_to_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/start_menu.tscn")

func get_display_name() -> String:
	return Settings.player_name if Settings.player_name != "" else "Spieler"

func update_score_label():
	$Hud.get_node("ScoreLabel").text = get_display_name() + "  |  SCORE: " + str(score)

# snake
func generate_snake():
	old_data.clear()
	snake_data.clear()
	snake.clear()
	# create tail
	for i in range(3):
		add_segment(start_pos + Vector2(0,i))
		
func add_segment(pos):
	snake_data.append(pos)
	var segement = snake_scene.instantiate()
	segement.position = (pos * cell_size) + Vector2(0, cell_size)
	segement.add_theme_stylebox_override("panel", get_segment_style(segement))
	add_child(segement)
	snake.append(segement)

# Kopiert den Stil aus snake_segment.tscn (runde Ecken) und setzt die Farbe aus den Einstellungen.
# Wird einmal pro Spiel erzeugt und von allen Segmenten geteilt.
func get_segment_style(segment: Panel) -> StyleBoxFlat:
	if segment_style == null:
		segment_style = segment.get_theme_stylebox("panel").duplicate()
		segment_style.bg_color = Settings.snake_color
	return segment_style

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	move_snake()

# movement
func move_snake():
	if can_move:
		if Input.is_action_just_pressed("move_down") and direction!=up:
			direction = down
			can_move = false
			if not game_started:
				start_game()
		if Input.is_action_just_pressed("move_up") and direction!=down:
			direction = up
			can_move = false
			if not game_started:
				start_game()
		if Input.is_action_just_pressed("move_left") and direction!=right:
			direction = left
			can_move = false
			if not game_started:
				start_game()
		if Input.is_action_just_pressed("move_right") and direction!=left:
			direction = right
			can_move = false
			if not game_started:
				start_game()

func _on_move_timer_timeout() -> void:
	can_move = true
	old_data = [] + snake_data
	snake_data[0] += direction
	for i in range(len(snake_data)):
		# move segments one by one
		if i>0:
			snake_data[i] = old_data[i-1]
		snake[i].position = (snake_data[i] * cell_size) + Vector2(0, cell_size)
	check_out_of_bounds()
	check_self_eaten()
	check_food_eaten()

# checks
func check_out_of_bounds():
	if snake_data[0].x <0 or snake_data[0].x > cells - 1 or snake_data[0].y < 0 or snake_data[0].y > cells -1:
		end_game()
func check_self_eaten():
	for i in range(1, len(snake_data)):
		if snake_data[0] == snake_data [i]:
			end_game()
func check_food_eaten():
	# add segement
	if snake_data[0] == food_pos:
		score += 1
		update_score_label()
		add_segment(old_data[-1])
		move_food()

# food
func move_food():
	while regen_food:
		regen_food = false
		food_pos = Vector2(randi_range(0,cells-1), randi_range(0,cells-1))
		for i in snake_data:
			if food_pos == i:
				regen_food = true
	$Food.position = (food_pos * cell_size) + Vector2(0, cell_size)
	regen_food = true
