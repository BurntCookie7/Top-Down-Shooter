extends Node2D
@onready var player: CharacterBody2D = $".."

var gun: Node2D = null
@export var fallback_gun: PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if gun == null or not is_instance_valid(gun):
		gun = get_child(0)
	if not is_instance_valid(Global.equipped_gun):
		equip_gun(fallback_gun)
	else:
		equip_gun(Global.equipped_gun)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	if gun == null or not is_instance_valid(gun):
		gun = get_child(0)


func equip_gun(gun_scene: PackedScene):
	if is_instance_valid(gun):
		gun.queue_free()
	gun = gun_scene.instantiate()
	Global.equipped_gun = gun_scene
	player.max_ammunition = gun.data.default_capacity
	player.ammunition_remaining = player.max_ammunition
	add_child(gun)
	gun.global_position = global_position
	gun.global_rotation = global_rotation
