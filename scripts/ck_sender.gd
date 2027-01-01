extends Node2D

# Attach to the root node of ck_sender.tscn.
# Team 1 uses the defaults (1 and 2). On the right-hand sender, set 3 and 4.
@export var bottom_player_id: int = 1
@export var top_player_id: int = 2
@export var variant:String

const SERVE := 0   # target meaning "serve the burger"

# Positions are in the background TextureRect's own space, so they follow its scale and mirroring
const BOTTOM_AREA := Rect2(63, 93, 51, 67)
const TOP_AREA := Rect2(63, 30, 51, 63)
const BOTTOM_SLOT := Vector2(88, 148)
const TOP_SLOT := Vector2(88, 40)

var _finished := false
var _loaded := {}   # player id -> food waiting on that player's half

@onready var bottom_mate_button: TextureRect = $flag_button
@onready var bottom_serve_button: TextureRect = $flag_button2
@onready var top_mate_button: TextureRect = $flag_button3
@onready var top_serve_button: TextureRect = $flag_button4


func _ready() -> void:
	add_to_group("ck_sender")   # so the ghost script can find it

	# The background art must not swallow clicks
	$TextureRect.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Clicking your half of the sender places your selected food on it
	_add_load_area(BOTTOM_AREA, bottom_player_id, BOTTOM_SLOT)
	_add_load_area(TOP_AREA, top_player_id, TOP_SLOT)

	# Button colours follow the flags: "flag" = top, "flag2" = bottom, "flag3" = serve
	_setup_button(bottom_mate_button, $flag/TextureRect2, bottom_player_id, top_player_id)
	_setup_button(top_mate_button, $flag2/TextureRect2, top_player_id, bottom_player_id)
	_setup_button(bottom_serve_button, $flag3/TextureRect2, bottom_player_id, SERVE)
	_setup_button(top_serve_button, $flag3/TextureRect2, top_player_id, SERVE)


func _setup_button(button: TextureRect, flag_paper: CanvasItem, sender_id: int, target_id: int) -> void:
	button.self_modulate = flag_paper.modulate * flag_paper.self_modulate
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.gui_input.connect(_on_button_input.bind(sender_id, target_id))


func _on_button_input(event: InputEvent, sender_id: int, target_id: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_send(sender_id, target_id)


func _add_load_area(rect: Rect2, player_id: int, slot: Vector2) -> void:
	var area := Control.new()
	area.position = rect.position
	area.size = rect.size
	area.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	area.gui_input.connect(_on_area_input.bind(player_id, slot))
	$TextureRect.add_child(area)


func _on_area_input(event: InputEvent, player_id: int, slot: Vector2) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_load(player_id, slot)


func _load(player_id: int, slot: Vector2) -> void:
	var food = Food.selected_by_player.get(player_id, null)
	if _finished or not is_instance_valid(food):
		return

	var waiting = _loaded.get(player_id, null)
	if is_instance_valid(waiting) and waiting != food:
		print("Player %d's sender is already full" % player_id)
		return

	_release(food, player_id)
	food.current_station = self
	_loaded[player_id] = food
	var target: Vector2 = $TextureRect.get_global_transform() * slot
	create_tween().tween_property(food, "global_position", target, 0.3)


# Where this sender could move the food, used for the ghost icons
func ghost_targets(food) -> Array:
	var id: int = food.player_id
	if id != bottom_player_id and id != top_player_id:
		return []

	# Already loaded: show the teammate's corner
	if food.current_station == self:
		var mate := top_player_id if id == bottom_player_id else bottom_player_id
		var drop_point := get_tree().current_scene.find_child("receive_p%d" % mate, true, false) as Node2D
		return [drop_point.global_position] if drop_point else []

	# Otherwise show the loading spot, if it is free
	if is_instance_valid(_loaded.get(id, null)):
		return []
	var slot := BOTTOM_SLOT if id == bottom_player_id else TOP_SLOT
	return [$TextureRect.get_global_transform() * slot]


# Stations call this when they take a food away from the sender
func remove_food(food) -> void:
	for id in _loaded.keys():
		if is_same(_loaded[id], food):
			_loaded.erase(id)


func _send(sender_id: int, target_id: int) -> void:
	if _finished:
		return

	var food = _loaded.get(sender_id, null)
	if not is_instance_valid(food):
		print("Player %d has to put food on the sender first" % sender_id)
		return

	if target_id == SERVE:
		_serve(food, sender_id)
	else:
		_pass_to(food, sender_id, target_id)


func _pass_to(food: Food, sender_id: int, target_id: int) -> void:
	var drop_point := get_tree().current_scene.find_child("receive_p%d" % target_id, true, false) as Node2D
	if drop_point == null:
		push_warning("No drop point for player %d" % target_id)
		return

	_release(food, sender_id)
	food.player_id = target_id
	create_tween().tween_property(food, "global_position", drop_point.global_position, 0.3)


func _serve(food: Food, sender_id: int) -> void:
	if food.food_type != "burger" or variant == "tutorial":
		return

	_finished = true
	var burger = food.get_node("TextureButton")
	AutoloadCk.end_burger = burger.burger_content
	AutoloadCk.patty_state = burger.patty_cooked_level
	# The end screen expects 5 for players 1+2 and 6 for players 3+4
	AutoloadCk.end_players = 5 if bottom_player_id <= 2 else 6

	_release(food, sender_id)
	get_tree().current_scene._end_game()


# Take the food off its station, stop cooking and clear the selection
func _release(food: Food, sender_id: int) -> void:
	if is_instance_valid(food.current_station):
		food.current_station.remove_food(food)
	food.current_station = null

	var item = food.get_node("TextureButton")
	if "cook_rate" in item:
		item.cook_rate = 0.0

	food.self_modulate = Color.WHITE
	Food.selected_by_player[sender_id] = null
