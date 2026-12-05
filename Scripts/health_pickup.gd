extends Area2D
@export var Health_Amount: int = 10

var speed = 50
var can_pickup: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Global.player_health >= Global.player_max_health:
		can_pickup = false
	else:
		can_pickup = true


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if Global.player_health >= Global.player_max_health:
			return
		Global.player_health = min(Global.player_health + Health_Amount, Global.player_max_health)
		queue_free()
