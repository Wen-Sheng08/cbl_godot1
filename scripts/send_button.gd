extends TextureButton

@export var station: TextureButton
@export var target_player_id: int
@export var player_id: int

@export var color: Color
	 # a Marker2D placed in the receiver's quadrant

func _ready() -> void:
	self_modulate = color
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	var food = station.current_food
	
	if food == null or food.current_station != station:
		print("Food was not on colorstation: Rejected")
		return
	# same movement as your stations
	var drop_point = get_tree().current_scene.find_child("receive_p" + str(target_player_id), true, false)
	create_tween().tween_property(food, "global_position", drop_point.global_position, 0.3) #for loop this part for the array containing all foods on the color wheel.

	# hand the food over
	food.player_id = target_player_id
	food.self_modulate = Color.WHITE

	# the sender no longer has anything selected
	station.current_food = null
	food.current_station = null
	#also set the new current_food for the station (or add it to an array)
	Food.selected_by_player[player_id] = null
