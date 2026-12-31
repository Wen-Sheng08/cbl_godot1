extends Control

var extended := false
@export var movement := 300
@export var retract_pos := Vector2(-60,-86.5)
@export var extend_pos := Vector2()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	modulate.a = 0.6
	global_position = retract_pos
	extended = false

func _move_recipe():
	if extended:
		var tween = create_tween()
		tween.tween_property(self ,"global_position", retract_pos, 0.6)
		
		await tween.finished
		
		extended = false
		
	elif extended == false:
		modulate.a = 1
		var tween = create_tween()
		tween.tween_property(self ,"global_position", extend_pos, 0.3)
		
		await tween.finished
		
		extended = true



func _on_texture_button_pressed() -> void:
	_move_recipe()
