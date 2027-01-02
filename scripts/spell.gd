extends Resource
class_name Spell

# Nombre del hechizo (solo para identificarlo/debug)
@export var spell_name: String = "Spell"

# Prefijo de la animación de ataque, ej: "attack_projectile_"
# Se le agregará la dirección (down/up/left/right) al reproducirlo
@export var attack_animation_prefix: String = "attack_"

# Escena del proyectil a instanciar (vacío si es un ataque sin proyectil, ej: "hit")
@export var projectile_scene: PackedScene

# Duración de la pose de ataque (para animaciones de 1 solo frame)
@export var attack_duration: float = 0.25

# Tiempo de reutilización antes de poder lanzar este hechizo de nuevo
@export var cooldown: float = 0.3

# Si es true, el proyectil/efecto se lanza a mitad de la animación en vez de al inicio
@export var spawn_delay: float = 0.0

@export var spawn_offset: float = 20.0

# Para hechizos canalizados
@export var is_channeled: bool = false

# Hechizo de teletransporte
@export var is_teleport: bool = false

@export var teleport_distance: float = 120.0

@export var teleport_effect_scene: PackedScene

@export var mana_cost: float = 10.0

@export var channel_mana_per_second: float = 8.0
