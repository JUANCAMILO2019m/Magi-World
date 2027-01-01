extends Area2D

@export var speed: float = 200.0

var direction: Vector2 = Vector2.RIGHT

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func setup(start_direction: Vector2) -> void:

	direction = start_direction.normalized()
	rotation = direction.angle()

	if animated_sprite.sprite_frames.has_animation("fly"):
		animated_sprite.play("fly")

	await get_tree().create_timer(1.5).timeout  # tiempo de vida del orbe
	queue_free()


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
