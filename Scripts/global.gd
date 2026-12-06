extends Node

enum State{WALKING, RUNNING, SITTING, STANDING}
var can_sit: bool = false
var upgrade_menu
var enemy_drop_chance: Vector2 = Vector2(1,3)
var map_scene: PackedScene
var enemies_killed: int = 0
var won_round: bool = false
var player_health: int = 100
var player_max_health: int = 100
var player: Node2D
var map_container: Node
var map: Node2D
var wins: int = 1
var map_index: int = 0
var total_rounds: int = 5
var loops: int = 1
var enemy_amount: int = 1
var player_max_grenades = 3
var player_control_mode: String = "Mouse_Turn"
var enemy_damage_mult = 1.0
var enemy_health_mult = 2.0
var arachnophobia: bool = false
var benches: int = 1
var upgrades: int = 6
var ammo_per_pickup: int = 5
var enemies_active: bool
var grenade_scene: PackedScene = preload("res://Grenade.tscn")
var canvas_layer = null
var turn_sensitivity: float = 1.0
var upgrade_reroll_chance = 0.0
var save_path = "user://SaveData.cfg"
var egg_bombers_killed: int = 0
var area_bombers_killed: int = 0
var shotgunners_killed: int = 0
var grenade_radius: int = 0
var gem = preload("res://Gem.tscn")
var enemy_drop_mult: int = 1
var gem_drop_mult: int = 1
var pickup_rad_mult = 0
var pickup_speed: float = 5.0
var pickup_amount: int = 1
var gem_balance: int = 999
var price_increase_interval: int = 5
var price_mult: int = 1
var player_ui = null
var camera_mode: String = "Locked"
var equipped_gun: PackedScene = preload("res://PistolArm.tscn")
var unlocks: Dictionary[StringName, bool] = {
	"BasicGrenade": true,
	"BabySpider": false,
	"AreaGrenade": false,
	"Pistol": true,
	"ShotGun": false,
	"MP5": false,
	}
var upgrade_prices: Dictionary[StringName, int] = {
	
}
var purchesed_single_purchases: Array[BenchTable] = [
	
]


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if FileAccess.file_exists("user://SaveData.cfg"):
		pass
	else:
		var config_file = ConfigFile.new()
		config_file.save(save_path)
		save_game()
	load_game()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func wait(frames: int):
	for i in range(frames):
		await get_tree().physics_frame

func _physics_process(delta: float) -> void:
	pass

func restart():
	can_sit = false
	upgrade_menu
	enemies_killed = 0
	won_round = false
	player_health = 100
	player_max_health = 100
	wins = 1
	map_index = 0
	total_rounds = 5
	loops = 1
	grenade_radius = 0
	player_max_grenades = 3
	upgrades = 3
	pickup_rad_mult = 0
	pickup_speed = 5.0
	pickup_amount = 1
	gem_drop_mult = 1
	enemy_drop_mult = 1
	upgrade_prices.clear()
	gem_balance = 0
	upgrade_reroll_chance = 0.0
	player.grenades = player_max_grenades
	player.ammunition_remaining = player.max_ammunition
	#map_container.load_new_map(map_container.initial_map)
	get_tree().paused = false
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	#get_tree().reload_current_scene()
	
func save_game():
	var save_nodes = get_tree().get_nodes_in_group("Persist")
	#for node in save_nodes:
	
	for key in unlocks:
			save_value("Unlocks", key, unlocks[key])
	
	save_value("Player", "EquippedGrenade", grenade_scene.resource_path)
	save_value("Player", "EquippedGun", equipped_gun.resource_path)
	save_value("Player", "EggBombersKilled", egg_bombers_killed)
	save_value("Player", "AreaBombersKilled", area_bombers_killed)
	save_value("Player", "ShotGunnersKilled", shotgunners_killed)
	save_value("Player", "ControlMode", player_control_mode)
	save_value("Player", "CameraMode", camera_mode)
	

func save_value(section, key, variant):
	var config = ConfigFile.new()
	config.load(save_path)
	config.set_value(section, key, variant)
	config.save(save_path)
	
func load_game():
	var config = ConfigFile.new()
	if config.load(save_path) != OK:
		return #no save
	
	grenade_scene = load(config.get_value("Player", "EquippedGrenade"))
	equipped_gun = load(config.get_value("Player", "EquippedGun", preload("res://PistolArm.tscn")))
	egg_bombers_killed = config.get_value("Player", "EggBombersKilled", egg_bombers_killed)
	area_bombers_killed = config.get_value("Player", "AreaBombersKilled", area_bombers_killed)
	player_control_mode = config.get_value("Player", "ControlMode", player_control_mode)
	camera_mode = config.get_value("Player", "CameraMode", camera_mode)
	
	for unlock in unlocks:
		unlocks[unlock] = config.get_value("Unlocks", unlock, unlocks[unlock])
	
	
