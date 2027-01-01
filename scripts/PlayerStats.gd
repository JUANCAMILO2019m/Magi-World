extends Resource
class_name PlayerStats

@export var level: int = 1
@export var current_xp: int = 0
@export var xp_to_next_level: int = 100

@export var base_max_health: int = 100
@export var base_damage_multiplier: float = 1.0
@export var base_speed: float = 200.0

# Cuánto aumenta cada stat por nivel
@export var health_per_level: int = 10
@export var damage_per_level: float = 0.1
@export var speed_per_level: float = 2.0


func get_max_health() -> int:
	return base_max_health + (health_per_level * (level - 1))


func get_damage_multiplier() -> float:
	return base_damage_multiplier + (damage_per_level * (level - 1))


func get_speed() -> float:
	return base_speed + (speed_per_level * (level - 1))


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
	# Fórmula simple: cada nivel requiere 20% más XP que el anterior
	return int(100 * pow(1.2, level - 1))
