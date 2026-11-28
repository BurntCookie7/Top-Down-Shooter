extends Node2D
@onready var gun_sounds: AudioStreamPlayer = $GunSounds
@onready var muzzle_flash: LitPointLight2D = $LitDirectionalLight2D
@onready var bullet_spawn_position: Node2D = $BulletSpawnPosition

@export var bullet_scene: PackedScene = null

var reload_sound = preload("res://Audio/Reload.mp3")
var shot_sound = preload("res://Audio/Gunshot.mp3")
var base_position: Vector2
var base_rotation: float
var time: float = 0.0

var recoil: float = 0.0
var recoil_rot: float = 0.0
var recoil_tween: Tween
var lag: Vector2 = Vector2.ZERO

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("LeftClick") and gun_sounds.stream != reload_sound and not Global.player.sitting:
		shoot()
	if event.is_action_pressed("R") and not (gun_sounds.playing and gun_sounds.stream == reload_sound) and Global.player.reserves > 0 and Global.player.ammunition_remaining < Global.player.max_ammunition:
		gun_sounds.stream = reload_sound
		gun_sounds.pitch_scale = 1.0
		gun_sounds.play()
		await gun_sounds.finished
		for i in range(Global.player.max_ammunition - Global.player.ammunition_remaining):
			if Global.player.ammunition_remaining != Global.player.max_ammunition and Global.player.reserves > 0:
				Global.player.reserves -= 1
				Global.player.ammunition_remaining += 1
		gun_sounds.stream = shot_sound

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	base_position = position
	base_rotation = rotation


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	#time += delta
	#var vel: Vector2 = Global.player.velocity.rotated(-Global.player.rotation)
	#var speed_ratio = clampf(vel.length() / Global.player.SPEED, 0.0, 1.0)
	#var idle = Vector2(cos(time*9.0) * 0.5, absf(sin(time * 9.0)) * 2.0) * speed_ratio
	#var bob = Vector2(cos(time * 9.0) * 1.5, absf(sin(time * 9.0)) * 2.0) * speed_ratio
	#var target_lag = (-vel * 0.015).limit_length(5.0)
	#lag = lag.lerp(target_lag, 1.0 - exp(-delta * 8.0))
	#
	#position = base_position + idle + bob + lag + Vector2.LEFT * recoil
	#rotation = base_rotation + deg_to_rad(recoil_rot)

func shoot():
	if Global.player.ammunition_remaining > 0:
		muzzle_flash.energy = 1.0
		await Global.wait(5)
		muzzle_flash.energy = 0.0
		gun_sounds.pitch_scale = randf_range(0.9, 1.1)
		gun_sounds.play()
		Global.player.camera_shake(2.0)
		apply_recoil()
		for i in range(Global.player.bullets_shot):
			await Global.wait(1)
			spawn_bullets()
		Global.player.ammunition_remaining -= 1
		
func spawn_bullets():
	var rotation_offset: float = -20
	for i in range(3):
		var bullet = bullet_scene.instantiate()
		bullet.rotation_degrees = Global.player.rotation_degrees + rotation_offset
		get_tree().root.add_child(bullet)
		bullet.global_position = bullet_spawn_position.global_position
		rotation_offset += 20
	
func apply_recoil(distance: float = 6.0, kick_time: float = 0.04, return_time: float = 0.12):
	if recoil_tween:
		recoil_tween.kill()
	position = base_position
	var kick_offset: Vector2 = Vector2.UP * distance
	recoil_tween = create_tween()
	recoil_tween.tween_property(self, "position", base_position + kick_offset, kick_time).set_ease(Tween.EASE_OUT)
	recoil_tween.tween_property(self, "position", base_position, return_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
