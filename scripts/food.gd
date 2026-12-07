class_name Food
extends TextureButton

static var selected_by_player: Dictionary = {}   # shared by all ingredients: the one currently selected

@export var player_id: int
@export var cooked_color := Color.SADDLE_BROWN
@export var burnt_color := Color(0.1,0.1,0.1)
@export var raw_color := Color(1, 0.27, 0.21)
var cook_rate := 0.0   # level per second; set by whichever station the food is on

var cooked_level := 0.0:
	set(value):
		cooked_level = clampf(value, 0.0, 140.0)
		_update_color()

func _ready() -> void:
	pressed.connect(_on_pressed)
	_update_color()

func _process(delta:float):
	if cooked_level <= 130:
		cooked_level = cooked_level + cook_rate * delta

func _update_color():
	if cooked_level <= 100:
		self_modulate = raw_color.lerp(cooked_color, cooked_level / 100)
	elif cooked_level > 100:
		self_modulate = cooked_color.lerp(burnt_color, (cooked_level - 100) / 50)

func _on_pressed() -> void:
	var current_select = selected_by_player.get(player_id, null)
	
	if current_select == self:
		current_select = null
		self_modulate = self_modulate.lightened(0.3)
		return
		
	#if selected:
	#	selected.modulate = Color.WHITE   # un-highlight the previous one
		
	selected_by_player[player_id] = self
	self_modulate = self_modulate.darkened(0.3) 
	print(selected_by_player)
		
