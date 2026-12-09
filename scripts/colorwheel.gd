extends TextureButton

@export var player_id: int
@export var accepts: Array[StringName] = []   # empty = accepts anything
@export var cook_rate := 0.0                  # 0 = not a heat source	
@export var color_triangle: Color
@export var help_msg: String

var current_food = null

func _move_food(food):
	var target = global_position #+ size / 2 - food.size / 2
	create_tween().tween_property(food, "global_position", target, 0.3)
	current_food = food
	food.current_station = self

func _ready() -> void:
	pressed.connect(_on_pressed)
	self_modulate = color_triangle

func _on_pressed() -> void:
	var food = Food.selected_by_player.get(player_id, null)
	if food == null:
		print("food is null")
		return
	if not accepts.is_empty() and food.food_type not in accepts:
		print(help_msg)
		return
		
	_move_food(food)

	Food.selected_by_player[player_id] = null
