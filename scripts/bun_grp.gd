extends TextureButton

var rt_node = get_parent()

var top_bun = preload("res://scenes/buns_top.tscn")
var bottom_bun = preload("res://scenes/buns_btm.tscn")

@export var cut_stage: int = 0:
	set(value):
		cut_stage = value
		_split_buns()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _setup_klon(klon):
	get_tree().current_scene.find_child("Foods", true, false).add_child(klon) 
	klon.player_id = rt_node.player_id
	klon.global_position = self.global_position

func _split_buns():
	
	var top_klon = top_bun.instantiate()
	_setup_klon(top_klon)
	var bottom_klon = bottom_bun.instantiate()
	_setup_klon(bottom_klon)
	
	self.queue_free()
