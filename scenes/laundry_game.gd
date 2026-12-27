extends Node2D

# The clothes show up in this order.
@export var clothes: Array[Texture2D] = []
# The color of each piece, in the same order: Red, Yellow, Pink or Green.
@export var colors: Array[String] = []

# Numbers you can change.
@export var answer_time: float = 2.5
@export var wait_time: float = 1.0
@export var hand_speed: float = 0.3
@export var points_for_right: int = 1
@export var points_for_wrong: int = 1

var scores = {"Red": 0, "Yellow": 0, "Pink": 0, "Green": 0}
var already_clicked = []   # players who were wrong this round
var round_number = 0
var can_click = false
var game_over = false
var clothing_position = Vector2.ZERO


func _ready():
	$Baskets/Red.input_event.connect(red_input)
	$Baskets/Yellow.input_event.connect(yellow_input)
	$Baskets/Pink.input_event.connect(pink_input)
	$Baskets/Green.input_event.connect(green_input)
	$RoundTimer.timeout.connect(time_is_up)
	$RoundTimer.one_shot = true

	$UI/TimerBar.max_value = answer_time
	$UI/TimerBar.step = 0.01
	clothing_position = $Clothing.position
	$Clothing.hide()
	update_scores()
	next_round()


func _process(_delta):
	$UI/TimerBar.value = $RoundTimer.time_left


func next_round():
	await get_tree().create_timer(wait_time).timeout
	$Clothing.hide()

	# Stop when the list is finished.
	if round_number >= clothes.size():
		end_game()
		return

	already_clicked.clear()
	$UI/Message.text = ""
	$Clothing/Item.texture = clothes[round_number]

	# Move the hand down from above.
	$Clothing.position = clothing_position - Vector2(0, -200)
	$Clothing.show()
	var tween = create_tween()
	tween.tween_property($Clothing, "position", clothing_position, hand_speed)
	await tween.finished

	can_click = true
	$RoundTimer.start(answer_time)


func red_input(_viewport, event, _shape):
	check_click(event, "Red")


func yellow_input(_viewport, event, _shape):
	check_click(event, "Yellow")


func pink_input(_viewport, event, _shape):
	check_click(event, "Pink")


func green_input(_viewport, event, _shape):
	check_click(event, "Green")


func check_click(event, player):
	# Only react to a mouse click or a screen touch.
	if not (event is InputEventMouseButton or event is InputEventScreenTouch):
		return
	if not event.is_pressed():
		return
	if game_over:
		get_tree().reload_current_scene()
		return
	if not can_click or player in already_clicked:
		return
	if player == colors[round_number]:
		scores[player] += points_for_right
		update_scores()
		end_round(player + " gets a point!")

func time_is_up():
	end_round("Too slow!")


func end_round(text):
	can_click = false
	$RoundTimer.stop()
	$UI/Message.text = text
	round_number += 1
	next_round()


func update_scores():
	for color in scores:
		print("ADD SCORE")
		get_node("UI/Scores/" + color).text = str(scores[color])


func end_game():
	game_over = true
	var best = scores.values().max()
	var winners = ""
	for color in scores:
		if scores[color] == best:
			winners += color + " "
	$UI/Message.text = "Winner: " + winners + "\nClick a basket to play again"
