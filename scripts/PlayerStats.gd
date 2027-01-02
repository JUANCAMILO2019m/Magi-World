
extends Resource
class_name PlayerStats

@export var level: int = 1
@export var current_xp: int = 0
@export var xp_to_next_level: int = 100

@export var base_max_health: int = 100
@export var base_damage_multiplier: float = 1.0
@export var base_speed: float = 200.0

# Estadísticas de maná
@export var base_max_mana: float = 100.0
@export var current_mana: float = 100.0
@export var mana_regeneration: float = 5.0
@export var mana_per_level: float = 5.0

# Cuánto aumenta cada stat por nivel
@export var health_per_level: int = 10
@export var damage_per_level: float = 0.1
@export var speed_per_level: float = 2.0


func get_max_health() -> int:
	return base_max_health + (health_per_level * (level - 1))


func get_max_mana() -> float:
	return base_max_mana + (mana_per_level * (level - 1))


func get_damage_multiplier() -> float:
	return base_damage_multiplier + (damage_per_level * (level - 1))


func get_speed() -> float:
	return base_speed + (speed_per_level * (level - 1))


func regenerate_mana(delta: float) -> void:
	current_mana = minf(
		current_mana + mana_regeneration * delta,
		get_max_mana()
	)


func has_mana(cost: float) -> bool:
	return current_mana >= cost


func consume_mana(cost: float) -> bool:
	if not has_mana(cost):
		return false

	current_mana = maxf(0.0, current_mana - cost)
	return true


func add_xp(amount: int) -> bool:
	current_xp += amount
	var leveled_up = false

	while current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level
		level += 1
		xp_to_next_level = calculate_next_level_xp()
		leveled_up = true

	return leveled_up


func calculate_next_level_xp() -> int:
	# Cada nivel requiere 20% más XP que el anterior.
	return int(100 * pow(1.2, level - 1))
