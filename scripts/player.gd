extends CharacterBody2D

@export var spells: Array[Spell] = []
@export var stats: PlayerStats
@export var teleport_distance: float = 120.0
@export var teleport_cooldown: float = 3.0
@export var teleport_spell: Spell

const WALK_HOLD_TIME = 0.15

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var last_direction = "down"
var last_attack_direction: Vector2 = Vector2.DOWN
var hold_timer: float = 0.0
var is_attacking: bool = false
var can_attack: bool = true
var current_spell_index: int = 0
var current_health: int
var can_teleport: bool = true
var choosing_teleport: bool = false

var active_beam: Node = null
var channeling_spell: Spell = null


func _ready() -> void:
	print("MAGO INICIADO")

	if stats == null:
		stats = PlayerStats.new()

	current_health = stats.get_max_health()
	print("Nivel: ", stats.level, " | Vida: ", current_health, "/", stats.get_max_health())


func _physics_process(delta: float) -> void:

	var direction = Input.get_vector(
		"ui_left",
		"ui_right",
		"ui_up",
		"ui_down"
	)
	
	if Input.is_action_just_pressed("show_stats"):
		show_stats()
	
	if channeling_spell != null and Input.is_action_just_released("attack"):
		stop_channel()

	if is_attacking:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	
	# Activar modo de selección
	if Input.is_action_just_pressed("teleport") and can_teleport:
		if teleport_spell != null:
			choosing_teleport = true
			print("Selecciona el destino del teletransporte")

# Mientras seleccionamos el destino
	if choosing_teleport:

		velocity = Vector2.ZERO
		play_idle()

		# Cancelar con Escape
		if Input.is_action_just_pressed("ui_cancel"):
			choosing_teleport = false
			return

	# Confirmar destino con clic izquierdo
	if Input.is_action_just_pressed("teleport_click"):
		choosing_teleport = false
		use_teleport(get_global_mouse_position())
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

	velocity = direction * stats.get_speed()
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

	if projectile.has_method("set_damage_multiplier"):
		projectile.set_damage_multiplier(stats.get_damage_multiplier())

	return projectile


func take_damage(amount: int) -> void:
	current_health -= amount
	print("Jugador recibió daño: ", amount, " | Vida: ", current_health, "/", stats.get_max_health())
	if current_health <= 0:
		print("Jugador derrotado")


func add_experience(amount: int) -> void:
	var leveled_up = stats.add_xp(amount)
	print("XP ganada: ", amount, " | Total: ", stats.current_xp, "/", stats.xp_to_next_level)

	if leveled_up:
		on_level_up()


func on_level_up() -> void:
	print("¡SUBISTE DE NIVEL! Ahora eres nivel ", stats.level)
	current_health = stats.get_max_health()
	
func show_stats() -> void:
	print("========== ESTADÍSTICAS DEL MAGO ==========")
	print("Nivel: ", stats.level)
	print("Experiencia: ", stats.current_xp, "/", stats.xp_to_next_level)
	print("Vida: ", current_health, "/", stats.get_max_health())
	print("Velocidad: ", stats.get_speed())
	print("Multiplicador de daño: ", stats.get_damage_multiplier())
	print("===========================================")
	
func cast_teleport(spell: Spell, target_position: Vector2) -> void:

	is_attacking = true
	velocity = Vector2.ZERO

	# Calcular distancia entre jugador y mouse
	var movement = target_position - global_position

	# Limitar distancia máxima
	if movement.length() > spell.teleport_distance:
		movement = movement.normalized() * spell.teleport_distance

	# Comprobar obstáculos
	if test_move(global_transform, movement):
		is_attacking = false
		play_idle()
		return

	# Ocultar mago
	animated_sprite.visible = false

	# Animación de desaparición
	await play_teleport_effect(
		spell,
		"teleport_out",
		global_position
	)

	# Teletransportar al destino
	global_position += movement

	# Animación de aparición
	await play_teleport_effect(
		spell,
		"teleport_in",
		global_position
	)

	# Mostrar mago
	animated_sprite.visible = true

	is_attacking = false
	play_idle()
func play_teleport_effect(
	spell: Spell,
	animation_name: String,
	effect_position: Vector2
) -> void:

	print("===== PRUEBA TELEPORT =====")
	print("Animación solicitada: ", animation_name)
	print("Escena asignada: ", spell.teleport_effect_scene)

	if spell.teleport_effect_scene == null:
		print("ERROR: No hay escena asignada")
		return

	var effect = spell.teleport_effect_scene.instantiate()

	print("Escena instanciada: ", effect)

	if not effect is AnimatedSprite2D:
		print("ERROR: La raíz no es AnimatedSprite2D")
		effect.queue_free()
		return

	get_tree().current_scene.add_child(effect)

	effect.global_position = effect_position

	print("Posición del efecto: ", effect.global_position)
	print("Animaciones disponibles: ", effect.sprite_frames.get_animation_names())

	if not effect.sprite_frames.has_animation(animation_name):
		print("ERROR: No existe esta animación")
		effect.queue_free()
		return

	effect.visible = true
	effect.play(animation_name)

	print("Reproduciendo: ", effect.animation)
	print("¿Está reproduciéndose?: ", effect.is_playing())

	await effect.animation_finished

	print("Animación terminada")

	effect.queue_free()
	
func use_teleport(target_position: Vector2) -> void:
	if not can_teleport:
		return
	if teleport_spell == null:
		return
	can_teleport = false
	await cast_teleport(teleport_spell, target_position)
	await get_tree().create_timer(teleport_cooldown).timeout
	can_teleport = true
