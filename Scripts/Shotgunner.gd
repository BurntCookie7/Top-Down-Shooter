extends CharacterBody2D
@onready var navigation: NavigationAgent2D = $NavigationAgent2D
@onready var player = get_tree().get_first_node_in_group("Player")
@onready var raycast: RayCast2D = $Sprite2D/RayCast2D
@onready var bullet_spawn_position: Node2D = $Sprite2D/BulletSpawnPosition
@export var SPEED: float = 100.0
@onready var gun_sounds: AudioStreamPlayer = $GunSounds
@export var drops: DropTable
@export var total_health: int = 100.0
@onready var sprite: LitAnimatedSprite2D = $Sprite2D
@export var hit_color: Color = Color()
@export var bullet_scene: PackedScene
@export var damage: int = 5
@onready var health_bar: ProgressBar = $Node2D/ProgressBar
var health: int
var health_bar_offset: Vector2 = Vector2(13, -20)
var upgraded_material = preload("res://Shaders/Armored.tres")

func _ready() -> void:
	if Global.loops >= 2:
		var upgraded = bool(randi_range(0, 1))
		if upgraded:
			var sprite_material = sprite.material as ShaderMaterial
			sprite_material.shader = upgraded_material
			health_bar.max_value *= 1.5
			health_bar.max_value = round(health_bar.max_value)
			health = health_bar.max_value
			SPEED -= 10
	
	await get_tree().physics_frame
	update_target()
	health = total_health
	health_bar.top_level = true
	sprite.play()

func _physics_process(delta: float) -> void:
	manage_health()
	if navigation.is_navigation_finished():
		velocity = Vector2.ZERO
		move_and_slide()
		return
	health_bar.global_position = global_position + health_bar_offset
	var next_position := navigation.get_next_path_position()
	var direction := global_position.direction_to(next_position)
	velocity = direction * SPEED
	rotation = direction.angle()
	#manage_shooting()
	move_and_slide()

func _on_timer_timeout() -> void:
	update_target()
	

func hit():
	modulate = Color(1.0, 0.0, 0.0, 1.0)
	await Global.wait(3)
	modulate = Color(1.0, 1.0, 1.0, 1.0)

func update_target():
	if is_instance_valid(player):
		navigation.target_position = player.global_position
		
func manage_health():
	health_bar.value = health
	if health <= 0:
		drop_item()
		Global.enemies_killed += 1
		drops.drop_gems(global_position)
		queue_free()

func drop_item():
	var drop: Node2D = drops.pick_item().instantiate()
	Global.map.add_child(drop)
	drop.global_position = global_position
	drop.rotation = randf()


func shoot():
	await Global.wait(5)
	gun_sounds.pitch_scale = randf_range(0.9, 1.1)
	gun_sounds.play()
	spawn_bullets()
		
func spawn_bullets():
	var rotation_offset: float = -10
	for i in range(3):
		var bullet = bullet_scene.instantiate()
		bullet.collision_layer = 2
		bullet.collision_mask = 2
		bullet.rotation_degrees = rotation_degrees
		bullet.rotation_degrees += rotation_offset
		bullet.shot_by_enemy = true
		bullet.damage = damage
		get_tree().root.add_child(bullet)
		bullet.global_position = bullet_spawn_position.global_position
		rotation_offset += 10


func manage_shooting():
	if is_instance_valid(bullet_scene):
		if raycast.is_colliding():
			var target = raycast.get_collider()
			if is_instance_valid(target):
				if target.is_in_group("Player"):
					shoot()


func _on_shoot_timer_timeout() -> void:
	manage_shooting()
