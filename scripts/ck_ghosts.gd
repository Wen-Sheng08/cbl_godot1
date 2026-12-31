extends Node2D

# Add as a Node2D that is the LAST child of MgCook.
# Shows a faded copy of each selected food wherever it can move to.

const STATION_SCRIPT := preload("res://scripts/stove.gd")
const GHOST_ALPHA := 0.45

var _last_state := ""


func _process(_delta: float) -> void:
	var wanted := []   # [food, position] pairs
	for food in Food.selected_by_player.values():
		if is_instance_valid(food):
			for target in _targets_for(food):
				wanted.append([food, target])

	# Only rebuild when something changes
	var state := ""
	for entry in wanted:
		var button = entry[0].get_node("TextureButton")
		state += str(entry[0].get_instance_id(), entry[1], button.texture_normal, button.self_modulate)
	if state == _last_state:
		return
	_last_state = state

	for ghost in get_children():
		ghost.queue_free()
	for entry in wanted:
		_add_ghost(entry[0], entry[1])


func _targets_for(food) -> Array:
	var targets := []   # positions
	var seen := []      # stops two buttons on one spot from stacking ghosts

	for station in get_parent().find_children("*", "TextureButton", true, false):
		if station.get_script() != STATION_SCRIPT:
			continue
		if station.player_id != food.player_id or station == food.current_station:
			continue
		# Skips hidden stations and ones that can't be clicked (the cabinets)
		if not station.is_visible_in_tree() or station.mouse_filter == Control.MOUSE_FILTER_IGNORE:
			continue
		if not station.accepts.is_empty() and food.food_type not in station.accepts:
			continue
		var marker = station.get_parent().get_parent().get_node_or_null("Marker2D")
		if marker and marker.global_position not in seen:
			seen.append(marker.global_position)
			targets.append(marker.global_position)

	for sender in get_tree().get_nodes_in_group("ck_sender"):
		targets.append_array(sender.ghost_targets(food))

	return targets


func _add_ghost(food, target: Vector2) -> void:
	var button: TextureButton = food.get_node("TextureButton")
	var xform := button.get_global_transform()

	var ghost := TextureRect.new()
	ghost.texture = button.texture_normal
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.stretch_mode = int(button.stretch_mode)   # both enums use the same order
	ghost.size = button.size
	ghost.scale = xform.get_scale()
	ghost.rotation = xform.get_rotation()
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE   # clicks pass to the station below
	ghost.modulate = Color(button.self_modulate, GHOST_ALPHA)
	ghost.z_index = 3
	add_child(ghost)
	ghost.global_position = target + (xform.origin - food.global_position)
