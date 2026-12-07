extends Node2D

var rng = RandomNumberGenerator.new()

@export var angle: float = rng.randf_range(8,12)     # degrees left/right
@export var duration: float = 0   # time for each swing
@export var interval: float = rng.randf_range(0.8,1.2)   # pause between swings

var _tween: Tween

func start_wobble() -> void:
	stop_wobble()
	_tween = create_tween().set_loops()  # loops forever
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	_tween.tween_property(self, "rotation_degrees", -angle, duration)  # left
	_tween.tween_interval(interval)
	_tween.tween_property(self, "rotation_degrees", angle, duration * 2.0)  # across to right
	_tween.tween_interval(interval)
	#_tween.tween_property(self, "rotation_degrees", 0.0, duration)  # back to center

func stop_wobble() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	rotation_degrees = 0.0

func _ready() -> void:
	start_wobble()
