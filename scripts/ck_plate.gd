extends Node2D

@export var player_id: int
@export var counter: TextureButton

var plating_window = preload("res://scenes/ck_plating_window.tscn")
var plating_window_klon


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func _on_texture_button_pressed() -> void:
	if not counter:
		return
	
	var on_counter = counter.foods #still nodes!
	
	if plating_window_klon == null:
		plating_window_klon = plating_window.instantiate()
		get_tree().current_scene.add_child(plating_window_klon)
	
	plating_window_klon.global_position = self.global_position
	plating_window_klon._write_foods(on_counter, player_id)
	plating_window_klon.visible = true
	pass # Replace with function body.
