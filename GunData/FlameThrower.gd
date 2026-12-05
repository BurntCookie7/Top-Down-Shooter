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
		if not Global.player.in_menu:
			if Global.player.ammunition_remaining > 0:
				affects = true
				particles.emitting = true
	else:
		affects = false
		particles.emitting = false

func _physics_process(delta: float) -> void:
	await get_tree().create_timer(data.fire_rate).timeout
	damage_handler()


func _on_area_2d_body_entered(body: Node2D) -> void:
	if "health" in body:
		affected.append(body)

func damage_handler():
	for enemy in affected:
		if affects:
			enemy.health -= data.bullet_damage
			Global.player.ammunition_remaining -= 1

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body in affected:
		affected.erase(body)
