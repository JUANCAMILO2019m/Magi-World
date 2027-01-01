extends CharacterBody2D

@export var spells: Array[Spell] = []

const SPEED = 200.0
const WALK_HOLD_TIME = 0.15

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var last_direction = "down"
var last_attack_direction: Vector2 = Vector2.DOWN
var hold_timer: float = 0.0
var is_attacking: bool = false
var can_attack: bool = true
var current_spell_index: int = 0

var active_beam: Node = null
var channeling_spell: Spell = null


func _ready() -> void:
	print("MAGO INICIADO")


func _physics_process(delta: float) -> void:

	var direction = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)

	# Si se suelta la tecla de ataque mientras se canaliza un beam, detenerlo
	if channeling_spell != null and Input.is_action_just_released("attack"):
		stop_channel()

	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if direction != Vector2.ZERO:
		last_attack_direction = direction.normalized()

		if abs(direction.x) > abs(direction.y):
			if direction.x > 0:
				last_direction = "right"
			else:
				last_direction = "left"
		else:
			if direction.y > 0:
				last_direction = "down"
			else:
				last_direction = "up"

		hold_timer += delta

		if hold_timer < WALK_HOLD_TIME:
			play_animation("idle_" + last_direction)
		else:
			play_animation("walk_" + last_direction)

	else:
		hold_timer = 0.0
		play_idle()

	if Input.is_action_just_pressed("spell_1") and spells.size() > 0:
		current_spell_index = 0
		print("Hechizo seleccionado: ", spells[0].spell_name)

	if Input.is_action_just_pressed("spell_2") and spells.size() > 1:
		current_spell_index = 1
		print("Hechizo seleccionado: ", spells[1].spell_name)

	if Input.is_action_just_pressed("spell_3") and spells.size() > 2:
		current_spell_index = 2
		print("Hechizo seleccionado: ", spells[2].spell_name)

	if Input.is_action_just_pressed("spell_4") and spells.size() > 3:
		current_spell_index = 3
		print("Hechizo seleccionado: ", spells[3].spell_name)

	if Input.is_action_just_pressed("attack") and can_attack:
		launch_magic()

	velocity = direction * SPEED
	move_and_slide()


func play_animation(animation_name: String) -> void:

	if animated_sprite.sprite_frames.has_animation(animation_name):
		if animated_sprite.animation != animation_name:
			animated_sprite.play(animation_name)


func play_idle() -> void:

	var idle_name = "idle_" + last_direction

	if animated_sprite.sprite_frames.has_animation(idle_name):
		play_animation(idle_name)

	elif animated_sprite.sprite_frames.has_animation("idle"):
		play_animation("idle")

	else:
		play_animation("walk_" + last_direction)


func launch_magic() -> void:

	if spells.is_empty():
		print("No hay hechizos asignados")
		return

	var spell: Spell = spells[current_spell_index]

	# Hechizos canalizados (como el beam) usan su propio flujo
	if spell.is_channeled:
		start_channel(spell)
		return

	var attack_name = spell.attack_animation_prefix + last_direction

	can_attack = false

	if animated_sprite.sprite_frames.has_animation(attack_name):
		is_attacking = true
		animated_sprite.play(attack_name)

		if spell.spawn_delay > 0.0:
			await get_tree().create_timer(spell.spawn_delay).timeout

		spawn_projectile(spell)

		var remaining_time = spell.attack_duration - spell.spawn_delay
		if remaining_time > 0.0:
			await get_tree().create_timer(remaining_time).timeout

		is_attacking = false
		play_idle()
	else:
		print("No existe la animación: ", attack_name)
		spawn_projectile(spell)

	await get_tree().create_timer(spell.cooldown).timeout
	can_attack = true


func start_channel(spell: Spell) -> void:

	can_attack = false
	is_attacking = true
	channeling_spell = spell

	var attack_name = spell.attack_animation_prefix + last_direction

	if animated_sprite.sprite_frames.has_animation(attack_name):
		animated_sprite.play(attack_name)

	active_beam = spawn_projectile(spell)


func stop_channel() -> void:

	if active_beam and is_instance_valid(active_beam):
		active_beam.stop()

	var cooldown_time = 0.2
	if channeling_spell:
		cooldown_time = channeling_spell.cooldown

	active_beam = null
	channeling_spell = null
	is_attacking = false
	play_idle()

	await get_tree().create_timer(cooldown_time).timeout
	can_attack = true


func spawn_projectile(spell: Spell) -> Node:

	if spell.projectile_scene == null:
		return null

	var projectile = spell.projectile_scene.instantiate()

	get_tree().current_scene.add_child(projectile)

	projectile.global_position = global_position \
		+ last_attack_direction * spell.spawn_offset \
		+ Vector2(0, -8)

	projectile.setup(last_attack_direction)

	return projectile
