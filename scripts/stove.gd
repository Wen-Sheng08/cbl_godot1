extends TextureButton

@export var player_id: int
@export var accepts: Array[StringName] = []   # empty = accepts anything
@export var cook_rate := 0.0                  # 0 = not a heat source	

func _move_food(food):
	var target = global_position + size / 2 - food.size / 2
	create_tween().tween_property(food, "global_position", target, 0.3)


func _ready() -> void:
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	var food = Food.selected_by_player.get(player_id, null)
	if food == null:
		return
	if not accepts.is_empty() and food.id not in accepts:
		return

	_move_food(food)

	food.cook_rate = cook_rate     # stove heats it, any other station stops the cooking
	#food.modulate = Color.WHITE
	Food.selected_by_player[player_id] = null
