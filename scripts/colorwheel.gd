extends TextureButton

@export var player_id: int
@export var accepts: Array[StringName] = []   # empty = accepts anything
@export var cook_rate := 0.0                  # 0 = not a heat source	
@export var color_triangle: Color
@export var help_msg: String

var current_food = null
var foods = []

func _move_food(food):

	var drop_point = get_tree().current_scene.find_child("receive_p" + str(player_id), true, false)
	if drop_point:
		create_tween().tween_property(food, "global_position", drop_point.global_position, 0.3)
	
	food.current_station = self
	current_food = food

func _ready() -> void:
	pressed.connect(_on_pressed)
	self_modulate = color_triangle

func _on_pressed() -> void:
	var food = Food.selected_by_player.get(player_id, null)
	print(food)
	if food == null:
		print("food is null")
		return
	if not accepts.is_empty() and food.food_type not in accepts:
		print(help_msg)
		return
		
	_move_food(food)

	Food.selected_by_player[player_id] = null

func remove_food(food) -> void:
	foods.erase(food)
