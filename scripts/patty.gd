extends TextureButton

var cook_rate := 0.0   # level per second; set by whichever station the food is on

@export var cooked_color := Color.SADDLE_BROWN
@export var burnt_color := Color(0.1,0.1,0.1)
@export var raw_color := Color(1, 0.27, 0.21)
@export var cooked_level := 0.0:
	set(value):
		cooked_level = clampf(value, 0.0, 140.0)
		_update_color()

func _ready() -> void:
	_update_color()

func _process(delta:float):
	if cooked_level <= 130:
		cooked_level = cooked_level + cook_rate * delta

func _update_color():
	if cooked_level <= 100:
		self_modulate = raw_color.lerp(cooked_color, cooked_level / 100)
	elif cooked_level > 100:
		self_modulate = cooked_color.lerp(burnt_color, (cooked_level - 100) / 50)
