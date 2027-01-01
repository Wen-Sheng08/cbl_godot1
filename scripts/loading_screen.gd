extends Node2D

@export var game : PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().create_timer(3).timeout
	
	if game:
		get_tree().change_scene_to_packed(game)
