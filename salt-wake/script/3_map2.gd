extends ParallaxLayer

@export var cloud_speed2 := 20.0

func _process(delta):
	motion_offset.x += cloud_speed2 * delta
