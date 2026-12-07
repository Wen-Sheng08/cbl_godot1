extends TouchScreenButton

#var texture_closed = preload("res://assets/cabinet_mock1.png")
#var texture_open = preload("res://assets/cabinet_mock1_open.png")
#
#var state = "CLOSED"
#
#var textureTable = {
	#"OPEN":texture_open,
	#"CLOSED":texture_closed
#}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


#func _on_pressed() -> void:
	#if state == "CLOSED":
		#state = "OPEN"
	#elif state == "OPEN":
		#state = "CLOSED"
	#
	#self.texture_normal = textureTable[state]
	#
	#pass # Replace with function body.
