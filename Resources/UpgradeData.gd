class_name UpgradeData extends Resource


@export var id: StringName
@export var title: String
@export_multiline var description: String
@export var icon: Texture2D
@export var modifiers: Array[StatModifier]
@export var price: int
@export var single_purchase: bool = false
