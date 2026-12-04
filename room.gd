extends Node2D

var mess_scene = preload("res://mess.tscn")
var cleaned := 0
var goal := 10
var max_mess := 20
var menu_background: Panel
@onready var timer_label = $CanvasLayer/Timer
@onready var goaltxt = $CanvasLayer/goal
@onready var result = $CanvasLayer/Result
@onready var coin_label = $CanvasLayer/Coin
@onready var menu = $CanvasLayer/Menu
@onready var shop = $CanvasLayer/Shop
@onready var next_button = $"CanvasLayer/Menu/next level"
var chair_scene = preload("res://chair.tscn")

var chair_positions = [
	Vector2(180, 190),
	Vector2(1100, 190),
	Vector2(180, 590),
	Vector2(1100, 590)
]
var shift_won := false

func _physics_process(delta):
	timer_label.text = str(ceil($Timer.time_left))
	coin_label.text = "Coins: "+str(Global.coins)
	

func _ready():
	$Winsound.process_mode = Node.PROCESS_MODE_ALWAYS
	$loseSound.process_mode = Node.PROCESS_MODE_ALWAYS
	$CoinSound.process_mode = Node.PROCESS_MODE_ALWAYS
	create_boundaries()
	spawn_chairs()
	shop.back_pressed.connect(_on_shop_back_pressed)
	_style_menu()
	add_menu_background()
	menu.visible = false
	goal = 8 + Global.level*2 
	if Global.has_seen_instructions:
		$"CanvasLayer/Start Menu".visible = false
		$Timer.start(max(20, 45 - Global.level * 2))
	else:
		$"CanvasLayer/Start Menu".visible = true
	goaltxt.text = str(cleaned)+"/"+str(goal)
	for m in get_tree().get_nodes_in_group("mess"):
		m.cleaned.connect(_on_mess_cleaned)
	for i in 10:
		spawn_mess()

func _on_mess_cleaned():
	cleaned+= 1
	Global.coins += 1
	$CoinSound.play()
	goaltxt.text = str(cleaned)+"/"+str(goal)
	
func spawn_mess():
	var valid_position = false
	var spawn_position = Vector2.ZERO

	# Try up to 40 different positions
	for attempt in 40:
		var x = randf_range(50, 1230)
		var y = randf_range(130, 670)

		spawn_position = Vector2(x, y)
		valid_position = true

		for chair in get_tree().get_nodes_in_group("chairs"):
			if spawn_position.distance_to(chair.global_position) < 60:
				valid_position = false
				break

		if valid_position:
			break

	if not valid_position:
		return

	var m = mess_scene.instantiate()
	m.position = spawn_position
	add_child(m)
	m.cleaned.connect(_on_mess_cleaned)
	
func _on_timer_timeout():
	timer_label.text = "0"
	get_tree().paused = true

	shift_won = cleaned >= goal

	if shift_won:
		$Winsound.play()
		var extra = cleaned - goal
		Global.level += 1
		result.visible = true
		result.text = "YOU WIN!"

		await get_tree().create_timer(1.0).timeout

		for i in extra:
			Global.coins += 1
			coin_label.text = "Coins: " + str(Global.coins)
			result.text = "BONUS: + " + str(i + 1) + " COINS"
			await get_tree().create_timer(0.4).timeout
			$CoinSound.play()
	else:
		$loseSound.play()
		result.visible = true
		result.text = "SHIFT FAILED!"

	await get_tree().create_timer(1.0).timeout

	next_button.text = "NEXT LEVEL" if shift_won else "TRY AGAIN"
	menu.visible = true
	menu_background.visible = true


func _on_spawn_timer_timeout():
	if get_tree().get_nodes_in_group("mess").size() < max_mess:
		spawn_mess()


func _on_next_level_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_quit_pressed():
	get_tree().quit()

func _on_shop_button_pressed():
	menu.visible = false
	menu_background.visible = false
	shop.visible = true
	shop.refresh()

func _on_shop_back_pressed():
	menu.visible = true
	shop.visible = false
	menu_background.visible = true


func _style_menu():
	var background = Panel.new()
	background.name = "MenuBackground"
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color("#172333")
	panel_style.border_color = Color("#F5A623")
	panel_style.set_border_width_all(4)
	panel_style.set_corner_radius_all(12)

	panel_style.content_margin_left = 24
	panel_style.content_margin_right = 24
	panel_style.content_margin_top = 24
	panel_style.content_margin_bottom = 24

	background.add_theme_stylebox_override("panel", panel_style)

	# Add background behind existing menu elements
	menu.add_child(background)
	menu.move_child(background, 0)

	# Style buttons
	var next_btn = menu.get_node("next level")
	var shop_btn = menu.get_node("shop")
	var quit_btn = menu.get_node("quit")

	_style_button(next_btn, Color("#E89B27"))
	_style_button(shop_btn, Color("#347C91"))
	_style_button(quit_btn, Color("#A94343"))

	result.add_theme_font_size_override("font_size", 30)
	result.add_theme_color_override("font_color", Color("#FFD166"))



func _style_button(button: Button, button_color: Color):
	button.custom_minimum_size.y = 55
	button.add_theme_font_size_override("font_size", 20)

	var normal = StyleBoxFlat.new()
	normal.bg_color = button_color
	normal.set_corner_radius_all(5)
	normal.set_border_width_all(2)
	normal.border_color = Color("#F5E6C8")

	var hover = normal.duplicate()
	hover.bg_color = button_color.lightened(0.2)

	var pressed = normal.duplicate()
	pressed.bg_color = button_color.darkened(0.2)

	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", normal)

	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)


func add_menu_background():
	await get_tree().process_frame

	menu_background = Panel.new()
	menu_background.name = "MenuBackground"
	menu_background.mouse_filter = Control.MOUSE_FILTER_IGNORE

	menu_background.position = menu.position
	menu_background.size = menu.size

	var style = StyleBoxFlat.new()
	style.bg_color = Color("#172333")
	style.border_color = Color("#F5A623")
	style.set_border_width_all(4)
	style.set_corner_radius_all(12)

	menu_background.add_theme_stylebox_override("panel", style)

	$CanvasLayer.add_child(menu_background)
	$CanvasLayer.move_child(menu_background, menu.get_index())
	menu_background.visible = false

func create_wall(pos: Vector2, wall_size: Vector2):
	var wall = StaticBody2D.new()
	wall.position = pos
	wall.collision_layer = 1

	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = wall_size

	collision.shape = shape
	wall.add_child(collision)
	add_child(wall)


func create_boundaries():
	# Left and right walls
	create_wall(Vector2(30, 400), Vector2(40, 600))
	create_wall(Vector2(1250, 400), Vector2(40, 600))

	# Top and bottom walls
	create_wall(Vector2(640, 10.5), Vector2(1200, 40))
	create_wall(Vector2(640, 690), Vector2(1200, 40))


func spawn_chairs():
	if Global.level < 2:
		return

	for pos in chair_positions:
		var chair = chair_scene.instantiate()
		chair.position = pos
		chair.add_to_group("chairs")
		add_child(chair)

func _on_start_button_pressed():
	Global.has_seen_instructions = true
	$"CanvasLayer/Start Menu".visible = false
	$Timer.start(max(20, 45 - Global.level * 2))
