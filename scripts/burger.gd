extends TextureButton

@export var burger_content:Array
@export var patty_cooked_level:float
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#print(burger_content)
	print("burger spawned, with cooked level: " + str(patty_cooked_level))
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
