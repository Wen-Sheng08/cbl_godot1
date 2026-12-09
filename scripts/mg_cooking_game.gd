extends Node2D

var end_screen = preload("res://scenes/ck_endscreen.tscn")

var elapsed := 0.0
var running := true

func _process(delta: float) -> void:
	if running:
		elapsed += delta

func _end_game() -> void:
	running = false
	AutoloadCk.play_time = elapsed
# Called when the node enters the scene tree for the first time.
	get_tree().change_scene_to_packed(end_screen)
