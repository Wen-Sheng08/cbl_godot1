extends TextureButton

@export var player_id: int
@export var accepts: Array[StringName] = []   # empty = accepts anything
@export var cook_rate := 0.0                  # 0 = not a heat source	
@export var station_type : String

var current_food = null

func _move_food(food):
	var target = global_position #+ size / 2 - food.size / 2
	create_tween().tween_property(food, "global_position", target, 0.3)
	current_food = food
	food.current_station = self

func _cut_food(food):
	await get_tree().create_timer(5.0).timeout
	food.get_node("TextureButton").cut_stage = 1

func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	var food = Food.selected_by_player.get(player_id, null)
	print("OKAY")
	if food == null:
		return
	if not accepts.is_empty() and food.food_type not in accepts:
		print("Can't move that here!")
		return
	_move_food(food)
	
	if "cook_rate" in food.get_node("TextureButton"):
		food.get_node("TextureButton").cook_rate = cook_rate     # stove heats it, any other station stops the cooking
	
	if station_type == "cutting":
		_cut_food(food)
	#food.modulate = Color.WHITE
	Food.selected_by_player[player_id] = null
