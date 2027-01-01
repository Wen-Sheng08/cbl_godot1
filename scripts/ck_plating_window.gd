extends Node2D

var dummies = {
	"patty":preload("res://scenes/plt_patty.tscn"),
	"lettuce":preload("res://scenes/plt_lettuce.tscn"),
	"buns_top":preload("res://scenes/plt_buns_top.tscn"),
	"buns_btm":preload("res://scenes/plt_buns_btm.tscn")
}
var foods:= []
var ingredients:= []
var patty_cookedness = 0
var patty_color: Color
var needed = ["patty", "buns_top", "buns_btm"]

var burger_pre = preload("res://scenes/burger.tscn")
var player_id: int

@onready var plate = $Panel/plt_plate
@onready var ingredient_area: Control = $Panel/ingredient_area
@onready var message = $Panel/message

func _write_foods(array, id):
	foods.clear()
	ingredients.clear()
	player_id = id
	for i in array:
		if i.food_type:
			ingredients.append(i)
			foods.append(i.food_type)
			if i.food_type == "patty":
				var button = i.get_node("TextureButton")
				patty_cookedness = button.cooked_level
				patty_color = button.self_modulate
				#print("patty found, with cooked level: " + str(patty_cookedness))
	_spawn_foods()

func _delete_ingredients():
	for i in ingredients:
		i.queue_free()

func _spawn_foods():
	for i in foods:
		if i in dummies:
			var dummy = dummies[i].instantiate()
			ingredient_area.add_child(dummy)                 # sets dummy.size
			if dummy.name == "plt_patty" and patty_color:
				dummy.modulate = patty_color
			var spawn := Vector2(randf(), randf()) * ingredient_area.size
			var max_pos = (ingredient_area.size - dummy.get_node("TextureButton").size).max(Vector2.ZERO)
			dummy.position = spawn.clamp(Vector2.ZERO, max_pos)

func _ready() -> void:
	pass # Replace with function body.


func _on_close_pressed() -> void: #for close
	queue_free()


func _on_create_pressed() -> void:
	var burger_content_array = plate.current_burger
	if burger_content_array.is_empty():
		print("Silly you, trying to make an empty burger?")
		_on_close_pressed()
		return
	if needed.all(func(s): return s in burger_content_array):
		var burger_klon = burger_pre.instantiate()
		burger_klon.player_id = player_id
		burger_klon.food_type = "burger"
		burger_klon.get_node("TextureButton").burger_content = burger_content_array
		burger_klon.get_node("TextureButton").patty_cooked_level = patty_cookedness
		
		burger_klon.global_position = self.global_position
		get_tree().current_scene.find_child("Foods", true, false).add_child(burger_klon) 
		
		_delete_ingredients()
		_on_close_pressed()
	else:
		message.text = "Needs at least two bun
		 halves and a patty!"
		await get_tree().create_timer(0.5).timeout
		message.text = ""
