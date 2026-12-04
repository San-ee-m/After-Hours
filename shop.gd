extends Control

signal back_pressed

const UPGRADE_PRICES = [10, 15, 20]

var coins_label: Label
var upgrade_label: Label
var description_label: Label
var buy_button: Button
var back_button: Button


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_shop()
	refresh()
	visible = false


func _build_shop():
	# Dark background
	var background = ColorRect.new()
	background.color = Color(0.04, 0.06, 0.10, 0.96)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	# Center the shop panel
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 420)

	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.12, 0.16, 0.22)
	panel_style.border_color = Color(0.95, 0.62, 0.20)
	panel_style.set_border_width_all(4)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 30
	panel_style.content_margin_right = 30
	panel_style.content_margin_top = 25
	panel_style.content_margin_bottom = 25
	panel.add_theme_stylebox_override("panel", panel_style)

	center.add_child(panel)

	# Vertical layout
	var layout = VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	panel.add_child(layout)

	# Title
	var title = Label.new()
	title.text = "UPGRADE SHOP"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(1.0, 0.72, 0.30))
	layout.add_child(title)

	# Coins
	coins_label = Label.new()
	coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coins_label.add_theme_font_size_override("font_size", 24)
	layout.add_child(coins_label)

	# Separator
	var separator = HSeparator.new()
	layout.add_child(separator)

	# Upgrade name
	upgrade_label = Label.new()
	upgrade_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	upgrade_label.add_theme_font_size_override("font_size", 23)
	layout.add_child(upgrade_label)

	# Description
	description_label = Label.new()
	description_label.text = "Increase your cleaning zone size by 25% of its base size per upgrade."
	description_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description_label.add_theme_color_override("font_color", Color(0.8, 0.83, 0.88))
	layout.add_child(description_label)

	# Buy button
	buy_button = Button.new()
	buy_button.custom_minimum_size = Vector2(0, 60)
	buy_button.add_theme_font_size_override("font_size", 20)
	buy_button.pressed.connect(_on_buy_pressed)
	layout.add_child(buy_button)

	# Back button
	back_button = Button.new()
	back_button.text = "BACK"
	back_button.custom_minimum_size = Vector2(0, 48)
	back_button.pressed.connect(_on_back_pressed)
	layout.add_child(back_button)


func refresh():
	coins_label.text = "COINS: " + str(Global.coins)

	upgrade_label.text = "Cleaning Zone: " + str(Global.zone_upgrade) + " / 3"

	if Global.zone_upgrade >= 3:
		buy_button.text = "MAX LEVEL REACHED"
		buy_button.disabled = true
	else:
		var price = UPGRADE_PRICES[Global.zone_upgrade]
		buy_button.text = "BUY UPGRADE - " + str(price) + " COINS"
		buy_button.disabled = Global.coins < price


func _on_buy_pressed():
	if Global.zone_upgrade >= 3:
		return

	var price = UPGRADE_PRICES[Global.zone_upgrade]

	if Global.coins < price:
		return

	Global.coins -= price
	Global.zone_upgrade += 1
	refresh()


func _on_back_pressed():
	back_pressed.emit()
