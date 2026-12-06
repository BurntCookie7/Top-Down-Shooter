extends CharacterBody2D
@onready var sprites: Node2D = $Sprites
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var camera: Camera2D = $Camera2D
@onready var grenade_spawn_position: Node2D = $GrenadeSpawnPosition
@onready var death_screen: Control = $"../CanvasLayer/DeathScreen"
@onready var consumable_duration: Timer = $ConsumableDuration
@onready var gun_holder: Node2D = $Gun
@onready var gun = gun_holder.get_child(0)

@export var Stats: PlayerStats
var shake_strength = 0.0
enum Control_Mode{Mouse_Turn, Key_Turn}
@export var SPEED = 150.0
@export var TURN_SPEED: float = 0.02
@export var grenade_throw_strength: float = 1000
@export var pause_menu: Control
var reload_sound = preload("res://Audio/Reload.mp3")
var shot_sound = preload("res://Audio/Gunshot.mp3")
var hit_color: Color = Color(1.0, 0.0, 0.0, 1.0)
var reserves: int = 0
var grenades: int = 3
var max_ammunition: int = 15
var ammunition_remaining: int = 15
var speed_mult: float = 1
const JUMP_VELOCITY = -400.0
var turn_amount = 0.0
var state := Global.State.STANDING
var control_mode := Control_Mode.Mouse_Turn
var sitting: bool = false
var current_bench: Node2D = null
var sitting_position = null
var aiming: bool = false
var bullets_shot: int = 1
var pulling: Array[Area2D]
var in_menu: bool = false
var selection_index: int = 0
var active_consumable: ConsumableData = null
var damage_mult: float = 1.0
var turn_mult: float = 1.0


func _ready() -> void:
	Global.player = self
	control_mode = Control_Mode.get(Global.player_control_mode)
	SignalBus.player_entered_bench.connect(bench_entered)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	await get_tree().physics_frame
	Global.can_sit = false

func _input(event: InputEvent) -> void:
	if control_mode == Control_Mode.Mouse_Turn:
			if event is InputEventMouseMotion:
				turn_amount += event.relative.x
	
	if event.is_action_pressed("ESC") and not death_screen.visible and not in_menu:
		if not in_menu:
			pause_menu.show()
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			get_tree().paused = not get_tree().paused

	if event.is_action_pressed("Q") and not event.is_echo():
		if grenades > 0:
			spawn_grenade()
			grenades -= 1
	if event is InputEventMouseButton and event.pressed:
		if not in_menu:
			match event.button_index:
				MOUSE_BUTTON_WHEEL_UP:
					selection_index = wrapi(selection_index + 1, 0, 4)
				MOUSE_BUTTON_WHEEL_DOWN:
					selection_index = wrapi(selection_index - 1, 0, 4)

func bench_entered(bench, sitting_pos):
	#print("entered bench")
	current_bench = bench
	sitting_position = sitting_pos

func bench_left():
	pass

func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	pull(delta)
	handle_camera_mode()
	if control_mode != Control_Mode.get(Global.player_control_mode):
		control_mode = Control_Mode.get(Global.player_control_mode)
	if Global.player_health <= 0:
		Global.player_ui.manual_update()
		death_screen.show()
		remove_active_consumable()
		Global.save_game()
		get_tree().paused = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	shake_strength = move_toward(shake_strength, 0.0, 40.0 * delta)
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_strength
	if Input.is_action_just_pressed("E") and is_instance_valid(current_bench) and Global.can_sit:
		match sitting:
			true:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
				state = Global.State.STANDING
				sitting = false
				collision.disabled = false
				current_bench.unload_upgrades()
			false:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				state = Global.State.SITTING
				sitting = true
				rotation = current_bench.rotation - deg_to_rad(90)
				global_position = sitting_position
				current_bench.load_upgrades()
				collision.disabled = true
	if not sitting and not in_menu:
		#print("turn_amount=", turn_amount, " (", typeof(turn_amount), ")  TURN_SPEED=", TURN_SPEED, " (", typeof(TURN_SPEED), ")  sens=", Global.turn_sensitivity, " (", typeof(Global.turn_sensitivity), ")")
		rotation += turn_amount * TURN_SPEED * Global.turn_sensitivity * turn_mult
		turn_amount = 0.0
		match control_mode:
			Control_Mode.Mouse_Turn:
				var input_direction := Input.get_vector( "Down", "Up", "Left", "Right")
				if input_direction:
					if Input.is_action_pressed("Shift"):
						state = Global.State.RUNNING
					else:
						state = Global.State.WALKING
					velocity = input_direction.rotated(rotation) * SPEED
				else:
					state = Global.State.STANDING
					velocity = velocity.move_toward(Vector2.ZERO, SPEED/5)
			Control_Mode.Key_Turn:
				var turn := Input.get_axis("Left", "Right")
				var forward := Input.get_axis("Down", "Up")
				var directions := Vector2(forward, turn)
				if forward:
					if Input.is_action_pressed("Shift"):
						state = Global.State.RUNNING
					else:
						state = Global.State.WALKING
					velocity = transform.x * forward * SPEED
				else:
					state = Global.State.STANDING
					velocity = velocity.move_toward(Vector2.ZERO, SPEED/5)
				if turn:
					global_rotation += turn * TURN_SPEED * Global.turn_sensitivity
	else:
		velocity = Vector2.ZERO

	state_handler()
	move_and_slide()
		
func camera_shake(amount: float):
	shake_strength = max(shake_strength, amount)

func spawn_grenade() -> void:
	var grenade = Global.grenade_scene.instantiate()
	grenade.global_position = grenade_spawn_position.global_position
	grenade.rotation = rotation
	Global.map_container.get_child(0).add_child(grenade)
	grenade.throw(global_transform.x, grenade_throw_strength, "Player")
	grenade.linear_velocity += velocity * 0.5

func handle_camera_mode():
	match Global.camera_mode:
		"Locked":
			camera.ignore_rotation = true
		"Turning":
			camera.ignore_rotation = false

func state_handler():
	match state:
		Global.State.STANDING:
			if aiming:
				play_anim("StandingAiming")
			else:
				play_anim("Standing")
			SPEED = 150 * speed_mult
			turn_mult = 1.0
		Global.State.WALKING:
			if aiming:
				play_anim("WalkingAiming")
			else:
				play_anim("Walking")
			SPEED = 150 * speed_mult
			turn_mult = 1.0
		Global.State.RUNNING:
			if aiming:
				play_anim("RunningAiming")
			else:
				play_anim("Running")
			SPEED = 250 * speed_mult
			turn_mult = 1.1
		Global.State.SITTING:
			aiming = false
			play_anim("Sitting")
			SPEED = 0
			turn_mult = 0.0
			velocity = Vector2.ZERO

 

func apply_upgrade(upgrade:UpgradeData, button):
	for mod in upgrade.modifiers:
		var target: Object = null
		if mod.stat in self:
			target = self
		elif mod.stat in Global:
			target = Global
		else:
			push_warning("Upgrade stat not found: " + str(mod.stat))
			continue
		if mod.stat in target:
			match mod.operation:
				mod.Operation.ADD:
					target.set(mod.stat, target.get(mod.stat) + mod.amount)
				mod.Operation.SUBTRACT:
					target.set(mod.stat, target.get(mod.stat) - mod.amount)
				mod.Operation.MULTIPLY:
					target.set(mod.stat, target.get(mod.stat) * mod.amount)
				mod.Operation.DIVIDE:
					if mod.amount != 0.0:
						target.set(mod.stat, target.get(mod.stat) / mod.amount)
				mod.Operation.SET:
					target.set(mod.stat, mod.amount)
		button.queue_free()

func apply_consumable(consumable:ConsumableData):
	if active_consumable == null:
		active_consumable = consumable
		for mod in consumable.modifiers:
			var target: Object = null
			if mod.stat in self:
				target = self
			elif mod.stat in Global:
				target = Global
			else:
				push_warning("Upgrade stat not found: " + str(mod.stat))
				continue
			target.set(mod.stat, target.get(mod.stat) + mod.amount)
		consumable_duration.start(consumable.duration)
		
	

func remove_active_consumable():
	if active_consumable != null:
		for mod in active_consumable.modifiers:
			var target: Object = null
			if mod.stat in self:
				target = self
			elif mod.stat in Global:
				target = Global
			else:
				push_warning("Upgrade stat not found: " + str(mod.stat))
				continue
			target.set(mod.stat, target.get(mod.stat) - mod.amount)
		active_consumable = null
			

func finish_bench():
	current_bench.remove_upgrades()
	state = Global.State.STANDING
	sitting = false
	collision.set_deferred("disabled", false)
	Global.can_sit = false
	current_bench.queue_free()
	in_menu = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Global.enemies_killed = 0
	if Global.wins % 5 == 0:
		if Global.map_index >= len(Global.map_container.map_cycle) - 1:
			Global.map_index = 0
			Global.loops += 1
		else:
			Global.map_index += 1
	Global.wins += 1
	Global.map_container.load_new_map(Global.map_container.map_cycle[Global.map_index])
		
	#if Global.wins >= Global.total_rounds:
		#if Global.map_index >= len(Global.map_container.map_cycle) - 1:
			#Global.map_index = 0
			#Global.loops += 1
		#else:
			#Global.map_index += 1
		#Global.wins = 1
		#Global.map_container.load_new_map(Global.map_container.map_cycle[Global.map_index])
	#else:
		#Global.map_container.load_new_map(Global.map_container.map_cycle[Global.map_index])
		#Global.wins += 1

func play_anim(anim: StringName):
	for sprite in sprites.get_children():
		sprite.play(anim)

func pull(delta):
	for item in pulling:
		if is_instance_valid(item):
			if "speed" in item:
				item.look_at(global_position)
				item.global_position = item.global_position.move_toward(global_position, item.speed * Global.pickup_speed * delta)
				item.speed += 0.5

func _on_pickup_range_area_entered(area: Area2D) -> void:
	if area.is_in_group("Pullable"):
		if area.can_pickup:
			pulling.append(area)


func _on_consumable_duration_timeout() -> void:
	remove_active_consumable()
