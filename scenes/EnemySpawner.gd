
extends Node2D

@export var enemy_scene: PackedScene
@export var respawn_time: float = 10.0

var enemies_parent: Node


func _ready() -> void:
	enemies_parent = get_parent()

	for spawn_point in get_children():
		if spawn_point is Marker2D:
			spawn_enemy(spawn_point)


func spawn_enemy(spawn_point: Marker2D) -> void:

	if enemy_scene == null:
		return

	if not is_instance_valid(spawn_point):
		return

	var enemy = enemy_scene.instantiate()

	enemy.tree_exited.connect(
		_on_enemy_removed.bind(spawn_point),
		CONNECT_ONE_SHOT
	)

	call_deferred("_add_enemy_to_tree", enemy, spawn_point)


func _add_enemy_to_tree(enemy: Node2D, spawn_point: Marker2D) -> void:

	if not is_inside_tree():
		enemy.free()
		return

	if not is_instance_valid(spawn_point):
		enemy.free()
		return

	if not is_instance_valid(enemies_parent):
		enemy.free()
		return

	enemies_parent.add_child(enemy)

	enemy.global_position = spawn_point.global_position


func _on_enemy_removed(spawn_point: Marker2D) -> void:

	await get_tree().create_timer(respawn_time).timeout

	if not is_inside_tree():
		return

	if not is_instance_valid(spawn_point):
		return

	spawn_enemy(spawn_point)
