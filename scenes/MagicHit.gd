extends Area2D

@export var speed: float = 100.0  # más lento que el orbe, es solo un empujón corto

var direction: Vector2 = Vector2.RIGHT

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func setup(start_direction: Vector2) -> void:

	direction = start_direction.normalized()
	rotation = direction.angle()

	if animated_sprite.sprite_frames.has_animation("fly"):
		animated_sprite.play("fly")

	await get_tree().create_timer(0.4).timeout
	queue_free()


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
