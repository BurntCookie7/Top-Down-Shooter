class_name GunData extends Resource

@export var name: StringName
@export var bullet_scene: PackedScene
## Determines if the gun fires every click or while the fire button is held
@export var is_automatic: bool
## How far back the players arm moves when the gun is shot
@export var recoil_strength: float
## How many bullets spawn per the call of the shoot() function before ant upgrades
@export var bullets_per_shot: int = 1
## The spread of the bullets in degrees
## starting at -spread * bullets_per_shot and ending at spread
@export_custom(PROPERTY_HINT_NONE, "suffix:Deg") var spread: float = 0
## The amount a single bullet damages an enemy
@export var bullet_damage: int = 40
## The amount of time in seconds it takes before an automatic gun fires again
@export var fire_rate: float = 1.0
## The maximum bullet capacity that the gun starts with before any upgrades
@export var default_capacity: int = 10
## The amound of time it takes to reload in seconds
@export var reload_time: float = 1
@export var reload_sound: AudioStream
@export var shot_sound: AudioStream
