extends Node2D
@export var food_type:String
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_texture_button_pressed() -> void:
	#move over to the plate
	var plate = get_tree().current_scene.find_child("plt_plate", true, false)
	var plate_rect = plate.get_node("TextureRect")
	var target = plate_rect.global_position +  plate_rect.size / 2
	if not target:
		print("Plate wasn't found :(")
		return
	plate._write_burger(self.food_type)
	self.z_index = plate.current_burger.size()
	create_tween().tween_property(self, "global_position", target, 0.3)
	
	
	pass # Replace with function body.
