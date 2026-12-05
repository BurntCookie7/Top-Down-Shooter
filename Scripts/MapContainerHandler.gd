extends Node

@export var initial_map: PackedScene
@export var enemies_container: Node
@export var map_cycle: Array[PackedScene]
@export var enemy_selection: DropTable
@export var boss_selection: DropTable
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.map_container = self
	load_new_map.call_deferred(initial_map)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
	
func load_new_map(map: PackedScene) -> void:
	Global.enemies_killed = 0
	Global.won_round = false
	if is_instance_valid(Global.map):
		var prev_map = Global.map
		if is_instance_valid(prev_map):
			for child in prev_map.get_children():
				if is_instance_valid(child):
					#remove_child(child)
					child.queue_free()
			remove_child(prev_map)

	if enemies_container:
		for enemy in enemies_container.get_children():
			enemy.queue_free()

	Global.map_scene = map
	var map_instance := map.instantiate()
	map_instance.z_index = -10
	add_child(map_instance)
	Global.map = map_instance
	if "enemy_amount" in map_instance:
		var scaled: int = 5 + Global.wins * Global.loops
		map_instance.enemy_amount = scaled
		Global.enemy_amount = scaled
	var spawn_point := map_instance.get_node_or_null("PlayerSpawn") as Node2D
	if spawn_point and is_instance_valid(Global.player):
		Global.player.global_position = spawn_point.global_position
	
