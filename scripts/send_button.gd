extends TextureButton

@export var station: TextureButton
@export var target_player_id: int
@export var player_id: int
@export var cook_rate := 0.0    

@export var color: Color


	 # a Marker2D placed in the receiver's quadrant

func _ready() -> void:
	self_modulate = color
	pressed.connect(_on_pressed)

func _send_out(burger):
	var burger_attr = burger.get_node("TextureButton").burger_content
	print(burger_attr)
	
	AutoloadCk.end_burger = burger_attr
	AutoloadCk.end_players = burger.player_id
	AutoloadCk.patty_state = burger.get_node("TextureButton").patty_cooked_level
	
	get_tree().current_scene._end_game()
func _on_pressed() -> void:
	var food = station.current_food
	
	if food == null or food.current_station != station:
		print("Food was not on colorstation: Rejected")
		return
	# same movement as your stations
	if "cook_rate" in food.get_node("TextureButton"):
		food.get_node("TextureButton").cook_rate = cook_rate  
	
	var drop_point = get_tree().current_scene.find_child("receive_p" + str(target_player_id), true, false)
	if drop_point:
		create_tween().tween_property(food, "global_position", drop_point.global_position, 0.3) #for loop this part for the array containing all foods on the color wheel.

	# hand the food over
	food.player_id = target_player_id
	food.self_modulate = Color.WHITE
	if target_player_id == 5:
		var burger = station.current_food
		_send_out(burger)
	
	# the sender no longer has anything selected
	station.current_food = null
	food.current_station = null
	#also set the new current_food for the station (or add it to an array)
	Food.selected_by_player[player_id] = null
