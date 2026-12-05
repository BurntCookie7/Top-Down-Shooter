@tool
extends Control

@onready var texture_rect: TextureRect = $Panel/TextureRect
@onready var label: Label = $Panel/Panel/Label
@onready var equip: Button = $Panel/Equip

@export var gun_data: GunData
@export var identifier: StringName
@export var image: Texture2D
@export var gun_scene: PackedScene
@export var Inspector: Control
@export_multiline var Description: String
@export var unlocked: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if identifier in Global.unlocks:
		unlocked = Global.unlocks.get(identifier)
		if unlocked:
			equip.disabled = false
			texture_rect.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			equip.disabled = true
			texture_rect.modulate = Color(0.0, 0.0, 0.0, 1.0)
	else:
		equip.disabled = false
		texture_rect.modulate = Color(1.0, 1.0, 1.0, 1.0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	label.text = gun_data.name
	texture_rect.texture = image
	
func _physics_process(delta: float) -> void:
	if Global.equipped_gun == gun_scene:
		equip.text = "Equipped"
	else:
		equip.text = "Equip"


func _on_equip_pressed() -> void:
	Global.player.gun_holder.equip_gun(gun_scene)
	Inspector.inspector_title.text = gun_data.name
	Inspector.description.text = Description
	Global.save_game()
