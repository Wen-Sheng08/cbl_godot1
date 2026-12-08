extends TextureButton

var textures = {
	0: preload("res://assets/gb_lettuce_mock1.png"), #full sprite
	1: preload("res://assets/chopped_gb_lettuce.png") #chopped sprite
}

@export var cut_stage: int = 0:
	set(value):
		cut_stage = value
		_update_texture()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _update_texture():
	texture_normal = textures[cut_stage]
