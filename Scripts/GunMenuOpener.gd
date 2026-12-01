extends StaticBody2D
@onready var sprite_2d_2: Sprite2D = $Sprite2D2

@export var menu_scene: PackedScene

var can_open: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("E") and can_open and not Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		Global.load_game()
		if Global.shotgunners_killed >= 10:
			Global.unlocks["ShotGun"] = true
		var menu = menu_scene.instantiate()
		Global.canvas_layer.add_child(menu)
		Global.player.in_menu = true
		menu.name = "GunMenu"
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		can_open = true
		sprite_2d_2.show()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		can_open = false
		sprite_2d_2.hide()
