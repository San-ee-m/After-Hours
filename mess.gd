extends Area2D

var clean_prog :=0.0
var clean_time := 2.5
var being_cleaned:= false

signal cleaned
func clean(delta):
	being_cleaned = true
	clean_prog += delta
	if clean_prog >= clean_time:
		cleaned.emit()
		queue_free()

func _physics_process(delta):
	if being_cleaned == false:
		clean_prog -= delta*0.5
		clean_prog = clampf(clean_prog,0.0,clean_time)
	being_cleaned = false
	var factor := clean_prog/clean_time
	scale = Vector2.ONE*(1-factor)
