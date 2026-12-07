# CloudScroller.gd
extends ParallaxBackground

@export var wind_velocity: Vector2 = Vector2(28.0, 10.0) # Pixels per second

func _process(delta: float) -> void:
	scroll_offset += wind_velocity * delta
