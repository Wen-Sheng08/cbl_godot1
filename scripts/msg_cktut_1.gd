extends Node2D

@export var lifetime : float

func _ready() -> void:
	scale = Vector2(6,6)
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.0,1.0), 0.5)

func _lifetime():
	await get_tree().create_timer(lifetime).timeout
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0, 2)
	
	await tween.finished
	
	queue_free()
