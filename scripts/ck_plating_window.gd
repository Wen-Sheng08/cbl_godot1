extends Node2D

var dummies = {
	"patty":preload("res://scenes/plt_patty.tscn"),
	"lettuce":preload("res://scenes/plt_lettuce.tscn"),
	"buns_top":preload("res://scenes/plt_buns_top.tscn"),
	"buns_btm":preload("res://scenes/plt_buns_btm.tscn")
}
var foods:= []
var patty_cookedness = 0

var burger_pre = preload("res://scenes/burger.tscn")
var player_id: int

@onready var plate = $Panel/plt_plate
@onready var ingredient_area: Control = $Panel/ingredient_area

func _write_foods(array, id):
	foods.clear()
	player_id = id
	for i in array:
		if i.food_type:
			foods.append(i.food_type)
			if i.food_type == "patty":
				patty_cookedness = i.get_node("TextureButton").cooked_level
				#print("patty found, with cooked level: " + str(patty_cookedness))
	_spawn_foods()

func _spawn_foods():
	for i in foods:
		if i in dummies:
			var dummy = dummies[i].instantiate()
			ingredient_area.add_child(dummy)                 # sets dummy.size

			var spawn := Vector2(randf(), randf()) * ingredient_area.size
			var max_pos = (ingredient_area.size - dummy.get_node("TextureButton").size).max(Vector2.ZERO)
			dummy.position = spawn.clamp(Vector2.ZERO, max_pos)

func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_close_pressed() -> void: #for close
	self.visible = false
	pass # Replace with function body.


func _on_create_pressed() -> void:
	var burger_content_array = plate.current_burger
	if burger_content_array.is_empty():
		print("Silly you, trying to make an empty burger?")
		_on_close_pressed()
		return
	
	var burger_klon = burger_pre.instantiate()
	burger_klon.player_id = player_id
	burger_klon.food_type = "burger"
	burger_klon.get_node("TextureButton").burger_content = burger_content_array
	burger_klon.get_node("TextureButton").patty_cooked_level = patty_cookedness
	
	burger_klon.global_position = self.global_position
	get_tree().current_scene.find_child("Foods", true, false).add_child(burger_klon) 
	
	_on_close_pressed()
	pass # Replace with function body.
