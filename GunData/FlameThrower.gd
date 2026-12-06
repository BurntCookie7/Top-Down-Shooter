extends Node2D
@onready var gun_sounds: AudioStreamPlayer = $GunSounds
@onready var lit_directional_light_2d: LitPointLight2D = $LitDirectionalLight2D
@onready var particles: GPUParticles2D = $GPUParticles2D
@onready var area_2d: Area2D = $Area2D

@export var data: GunData
var affects: bool
var affected: Array
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	particles.emitting = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_pressed("LeftClick"):
		if Global.player.ammunition_remaining > 0:
			if not Global.player.in_menu:
				affects = true
				particles.emitting = true
	else:
		affects = false
		particles.emitting = false
		
	if Input.is_action_pressed("R") and Global.player.reserves > 0 and Global.player.ammunition_remaining < Global.player.max_ammunition:
		var reload_timer: SceneTreeTimer = get_tree().create_timer(data.reload_time)
		gun_sounds.stream = data.reload_sound
		gun_sounds.pitch_scale = 1.0
		while reload_timer.time_left > 0.0:
			if not gun_sounds.playing:
				gun_sounds.play()
			await Global.wait(1)
		gun_sounds.stop()
		for i in range(Global.player.max_ammunition - Global.player.ammunition_remaining):
			if Global.player.ammunition_remaining != Global.player.max_ammunition and Global.player.reserves > 0:
				Global.player.reserves -= 1
				Global.player.ammunition_remaining += 1
		gun_sounds.stream = data.shot_sound

func _physics_process(delta: float) -> void:
	await get_tree().create_timer(data.fire_rate).timeout
	damage_handler()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if "health" in body:
		if is_instance_valid(body):
			affected.append(body)

func damage_handler():
	for enemy in affected:
		if affects:
			if Global.player.ammunition_remaining > 0:
				enemy.health -= data.bullet_damage
				Global.player.ammunition_remaining -= 1

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body in affected:
		if is_instance_valid(body):
			affected.erase(body)
