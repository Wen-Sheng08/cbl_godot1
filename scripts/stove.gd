extends TextureButton

@export var player_id: int
@export var accepts: Array[StringName] = []   # empty = accepts anything
@export var cook_rate := 0.0                  # 0 = not a heat source	
@export var station_type : String

@export var marker: Marker2D      # optional; defaults to the station's own Marker2D
@export var spread := 1.0         # counters only: bigger = foods further apart

var start
# Where foods sit on a counter, relative to the marker
const COUNTER_OFFSETS: Array[Vector2] = [
	Vector2(0, 0), Vector2(-55, 0), Vector2(55, 0),
	Vector2(-28, -20), Vector2(28, 20), Vector2(28, -20), Vector2(-28, 20),
]

var foods = []
var _spots := {}   # spot number -> food standing on it

# Lowest spot number not in use (there is no limit)
func _free_spot() -> int:
	var i := 0
	while is_instance_valid(_spots.get(i, null)):
		i += 1
	return i

# Where this food would land, or null if it can't be placed here
func target_position(food):
	if food.current_station == self:
		return null
	var point: Marker2D = marker if marker else get_parent().get_parent().get_node_or_null("Marker2D")
	if point == null:
		return null
	if station_type != "counter":
		return point.global_position
	var i := _free_spot()
	var count := COUNTER_OFFSETS.size()
	# After the pattern is used up, start again, nudged a little
	var offset := COUNTER_OFFSETS[i % count] * spread + Vector2(8, 8) * floorf(float(i) / count)
	return point.global_position + offset

func _move_food(food):
	var target = target_position(food)
	_spots[_free_spot()] = food

	var old = food.current_station
	if old != null and old != self:
		old.remove_food(food)
	
	create_tween().tween_property(food, "global_position", target, 0.3)
	
	if not foods.has(food):
		foods.append(food)
	
	food.current_station = self
	
	#print(food.name + " Moved to: " + get_parent().name)
func _cut_food(food):
	await get_tree().create_timer(3.0).timeout
	food.get_node("TextureButton").cut_stage = 1

func _toast_food(food):
	await get_tree().create_timer(5.0).timeout
	food.get_node("TextureButton").brown_stage = 1

func _ready() -> void:
	start = position
	pressed.connect(_on_pressed)

func _on_pressed() -> void:
	var food = Food.selected_by_player.get(player_id, null)
	if food == null:
		_shake()
		return
	if not accepts.is_empty() and food.food_type not in accepts:
		print("Can't move that here!")
		_shake()
		return
	if target_position(food) == null:   # food already here, or no marker
		_shake()
		return
		
	_move_food(food)
	
	if "cook_rate" in food.get_node("TextureButton"):
		food.get_node("TextureButton").cook_rate = cook_rate     # stove heats it, any other station stops the cooking
	
	if station_type == "cutting":
		_cut_food(food)
	
	if station_type == "oven":
		_toast_food(food)
	#food.modulate = Color.WHITE
	Food.selected_by_player[player_id] = null

func remove_food(food) -> void:
	foods.erase(food)
	for i in _spots.keys():
		if is_same(_spots[i], food):
			_spots.erase(i)

func _shake():
	var shake_distance = 5
	var tween = create_tween()
	for i in 4:
		if start:
			tween.tween_property(self, "position", start + Vector2(shake_distance, 0), 0.03)
			tween.tween_property(self, "position", start - Vector2(shake_distance, 0), 0.03)
	tween.tween_property(self, "position", start, 0.05)
