extends TextureButton

var textures = {
	0: preload("res://assets/burger_top_raw.png"), #raw sprite
	1: preload("res://assets/burger_top_browned.png") #browned sprite
}

@export var brown_stage: int = 0:
	set(value):
		brown_stage = value
		_update_texture()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _update_texture():
	texture_normal = textures[brown_stage]
