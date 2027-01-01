extends Area2D

@export var speed: float = 300.0
@export var damage: int = 10

var direction: Vector2 = Vector2.RIGHT

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	animated_sprite.play("fly")
	body_entered.connect(_on_body_entered)


func setup(start_direction: Vector2) -> void:

	direction = start_direction.normalized()

	# Girar el efecto hacia la dirección del lanzamiento
	rotation = direction.angle()


func _physics_process(delta: float) -> void:

	global_position += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	print("Proyectil chocó con: ", body.name)
	queue_free()
