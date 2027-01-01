extends Area2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func setup(start_direction: Vector2) -> void:
	rotation = start_direction.normalized().angle()

	if animated_sprite.sprite_frames.has_animation("fly"):
		animated_sprite.play("fly")


func stop() -> void:
	queue_free()


func _on_body_entered(_body: Node2D) -> void:
	pass  # el beam no desaparece al chocar con paredes, se mantiene mientras lo sostienes
