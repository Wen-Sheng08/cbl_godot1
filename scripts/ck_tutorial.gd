extends Node2D

@export var comic: Node2D
@export var tutorial_game : Node2D
@export var retract_pos := Vector2()
@export var extend_pos := Vector2()
@export var arrow_pos := Marker2D
@export var msg_pos := Marker2D


var arrow = preload("res://scenes/tutorial_arrow.tscn")
var msg1 = preload("res://scenes/msg_cktut1.tscn")
var cooking_game = preload("res://scenes/mg_cooking.tscn")
var loading_screen = preload("res://scenes/loading_screen_ck.tscn")
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tutorial_game.visible = false
	comic.global_position = retract_pos
	_play_comic()
	pass # Replace with function body.

func _start_game():
	get_tree().change_scene_to_packed(loading_screen)

func _start_tutorial():
	var msg_klon = msg1.instantiate()
	msg_klon.global_position = msg_pos.global_position
	msg_klon.lifetime = 1000.0
	get_tree().current_scene.add_child(msg_klon)
	
	msg_klon._lifetime()
	
	await get_tree().create_timer(2).timeout
	
	tutorial_game.visible = true
	
func _instance_arrow():
	var arrow_klon = arrow.instantiate()
	arrow_klon.global_position = arrow_pos.global_position
	arrow_klon.start_game.connect(_retract_comic)
	
	get_tree().current_scene.add_child(arrow_klon)
	
func _retract_comic():
		
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(comic, "global_position", retract_pos, 1)
	
	await tween.finished
	
	comic.visible = false
	
	#_start_tutorial()
	_start_game()

func _play_comic():
	await get_tree().create_timer(1).timeout
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(comic, "global_position", extend_pos, 1)
	
	await get_tree().create_timer(1).timeout
	
	_instance_arrow()
func _load_tutorial():
	tutorial_game.visible = true
