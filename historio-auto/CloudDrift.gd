# CloudDrift.gd (Attach to CloudsSprite)
extends Sprite2D

@export var wind_velocity := Vector2(14.0, 4.0) # Pixels per second drifting East-Northeast

func _process(delta: float) -> void:
	if texture is NoiseTexture2D and texture.noise is FastNoiseLite:
		# Shifts the 3D noise offset smoothly so seamless clouds drift forever
		texture.noise.offset.x -= wind_velocity.x * delta
		texture.noise.offset.y -= wind_velocity.y * delta
