extends Node2D

signal return_to_main
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$BackToMain/Button.pressed.connect(_on_pressed)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _on_pressed() -> void:
	print("BACK!")
	return_to_main.emit(self)
	pass # Replace with function body.
