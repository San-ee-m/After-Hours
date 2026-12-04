extends CharacterBody2D

@onready var pivot = $VaccumPivot
@onready var animation = $Janitor
var cleaning := false

func _physics_process(delta):
	cleaning = false
	velocity = Input.get_vector("ui_left","ui_right","ui_up","ui_down")*300
	move_and_slide()
	pivot.look_at(get_global_mouse_position())
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var areas = $VaccumPivot/VaccumZone.get_overlapping_areas()
		for area in areas:
			if area.is_in_group("mess"):
				area.clean(delta)
				cleaning = true
	if cleaning:
		if not $CleaningSound.playing:
			$CleaningSound.play()
	else:
		$CleaningSound.stop()
	if Input.is_key_label_pressed(KEY_DOWN)or Input.is_key_label_pressed(KEY_UP) or Input.is_key_label_pressed(KEY_LEFT) or Input.is_key_label_pressed(KEY_RIGHT):
		animation.play()
	else:
		animation.stop()
func _ready():
	var zone = $VaccumPivot/VaccumZone
	var s = 1+Global.zone_upgrade*0.25
	zone.scale = Vector2(s,s)
	
