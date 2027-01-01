
extends CharacterBody2D

@export var speed: float = 80.0
@export var max_health: int = 30
@export var damage_to_player: int = 10
@export var attack_cooldown: float = 1.0
@export var xp_reward: int = 20

var current_health: int
var player: Node2D = null
var can_attack: bool = true

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detection_area: Area2D = $DetectionArea


func _ready() -> void:
	current_health = max_health
	detection_area.body_entered.connect(_on_detection_body_entered)
	detection_area.body_exited.connect(_on_detection_body_exited)


func _physics_process(_delta: float) -> void:

	if player and is_instance_valid(player):
		var direction = (player.global_position - global_position).normalized()
		velocity = direction * speed

		play_direction_animation(direction)

		if global_position.distance_to(player.global_position) < 24.0:
			if can_attack:
				attack_player()
	else:
		velocity = Vector2.ZERO
		if animated_sprite.sprite_frames.has_animation("idle"):
			animated_sprite.play("idle")

	move_and_slide()


func play_direction_animation(direction: Vector2) -> void:
	var anim_name = "walk_down"

	if abs(direction.x) > abs(direction.y):
		anim_name = "walk_right" if direction.x > 0 else "walk_left"
	else:
		anim_name = "walk_down" if direction.y > 0 else "walk_up"

	if animated_sprite.sprite_frames.has_animation(anim_name):
		if animated_sprite.animation != anim_name:
			animated_sprite.play(anim_name)


func attack_player() -> void:
	can_attack = false

	if player.has_method("take_damage"):
		player.take_damage(damage_to_player)

	await get_tree().create_timer(attack_cooldown).timeout
	can_attack = true


func take_damage(amount: int) -> void:
	current_health -= amount

	modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(0.1).timeout
	modulate = Color(1, 1, 1)

	if current_health <= 0:
		die()


func die() -> void:
	var player_node = get_tree().get_first_node_in_group("player")

	if player_node and player_node.has_method("add_experience"):
		player_node.add_experience(xp_reward)

	queue_free()


func _on_detection_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body


func _on_detection_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
