extends Node2D

var _move_tween : Tween
var _bob_tween : Tween

enum StateNum {WAITING_FOR_MOVE, IN_MOVE}
var state = StateNum.WAITING_FOR_MOVE
# Called when the node enters the scene tree for the first time.
var angle = 8
var duration = 0
var interval = 0.5
	
func bobbing():
	_bob_tween = create_tween().set_loops()  # loops forever
	_bob_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	_bob_tween.tween_property(self, "rotation_degrees", -angle, duration)  # left
	_bob_tween.tween_interval(interval)
	_bob_tween.tween_property(self, "rotation_degrees", angle, duration * 2.0)  # across to right
	_bob_tween.tween_interval(interval)
	#_tween.tween_property(self, "rotation_degrees", 0.0, duration)  # back to center

func move_to(target):
	if state != StateNum.WAITING_FOR_MOVE:
		return
	
	state = StateNum.IN_MOVE
	bobbing()
	_move_tween = create_tween()
	_move_tween.tween_property(self, "global_position", target.global_position, 5) \
	.set_trans(Tween.TRANS_SINE)
	#.set_trans(Tween.EASE_IN_OUT)
	_move_tween.finished.connect(_on_arrived.bind(target))

func _on_arrived(tag):
	stop_wobble()
	get_tree().current_scene._load_minigame(tag)
	pass

func stop_wobble() -> void:
	if _bob_tween:
		print("KILLED")
		_bob_tween.kill()
	rotation_degrees = 0.0
	state = StateNum.WAITING_FOR_MOVE
