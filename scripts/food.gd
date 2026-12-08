class_name Food
extends Node2D

static var selected_by_player: Dictionary = {}   # shared by all ingredients: the one currently selected

@export var player_id: int
@export var food_type:String
@onready var button = $TextureButton

var current_station = null
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	button.pressed.connect(_on_pressed)
	pass # Replace with function body.


func _on_pressed() -> void:
	var current_select = selected_by_player.get(player_id, null)
	print("Player " + str(player_id) + " selected " + self.name)
	if current_select == self:
		current_select = null
		self_modulate = self_modulate.lightened(0.3)
		return
		
	#if selected:
	#	selected.modulate = Color.WHITE   # un-highlight the previous one
		
	selected_by_player[player_id] = self
	self_modulate = self_modulate.darkened(0.3) 
	print(selected_by_player)
