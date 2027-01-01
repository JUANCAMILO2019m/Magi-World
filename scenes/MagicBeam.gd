extends Area2D

@export var damage: int = 5
@export var tick_interval: float = 0.3  # cada cuánto aplica daño mientras el enemigo está dentro

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var bodies_in_beam: Array = []
var tick_timer: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func setup(start_direction: Vector2) -> void:
	rotation = start_direction.normalized().angle()

	if animated_sprite.sprite_frames.has_animation("fly"):
		animated_sprite.play("fly")


func _process(delta: float) -> void:

	if bodies_in_beam.is_empty():
		return

	tick_timer += delta

	if tick_timer >= tick_interval:
		tick_timer = 0.0

		for body in bodies_in_beam:
			if is_instance_valid(body) and body.has_method("take_damage"):
				body.take_damage(damage)


func stop() -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		bodies_in_beam.append(body)


func _on_body_exited(body: Node2D) -> void:
	bodies_in_beam.erase(body)
