extends Panel

@onready var inspector_title: Label = $InspectorTitle
@onready var description: RichTextLabel = $Panel/Description

@export var options: Array[Control]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for option in options:
		if Global.equipped_gun == option.gun_scene:
			inspector_title.text = option.gun_data.name
			description.text = option.Description


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
