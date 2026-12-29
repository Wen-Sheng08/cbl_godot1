extends Node2D

# The clothes show up in this order.
@export var clothes: Array[Texture2D] = []
# The color of each piece, in the same order: Red, Yellow, Pink or Green.
@export var colors: Array[String] = []

# Numbers you can change.
@export var answer_time: float
@export var wait_time: float = 1.0
@export var hand_speed: float = 0.3
@export var points_for_right: int = 1
@export var points_for_wrong: int = 1
@export var wrong_wait_time: float = 2.0
@export var shake_distance: float = 15.0
@export var time_less_each_round: float = 0.1
@export var shortest_time: float = 1.0
var next_delay = 0.0

var scores = 0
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
	var delay = wait_time + next_delay
	next_delay = 0.0
	await get_tree().create_timer(delay).timeout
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
	$UI/TimerBar.max_value = answer_time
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
	#print(type_string(typeof(player)))
	if str(player) == colors[round_number]:
		scores += points_for_right
		update_scores()
		# Stop the game while the clothing moves.
		can_click = false
		$RoundTimer.stop()
		shake_basket(player)
		await move_to_basket(player)

		end_round("Nice work!")
	else:
		already_clicked.append(player)
		scores = max(scores - points_for_wrong, 0)
		update_scores()

		can_click = false
		$RoundTimer.stop()
		await move_to_basket(player)

		next_delay = wrong_wait_time
		end_round("Woops!")


func move_to_basket(player):
	var item = $Clothing/Item
	var start_position = item.position
	var start_scale = item.scale
	var target = get_node("Baskets/" + player + "/CollisionShape2D").global_position

	$Clothing/Hand.hide()

	# Move, shrink and fade at the same time.
	var tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(item, "global_position", target, 0.5)
	tween.tween_property(item, "scale", start_scale * 0.4, 0.5)
	tween.tween_property(item, "modulate:a", 0.0, 0.5)
	await tween.finished

	# Put everything back for the next piece.
	$Clothing.hide()
	$Clothing/Hand.show()
	item.position = start_position
	item.scale = start_scale
	item.modulate.a = 1.0


func time_is_up():
	end_round("Too slow!")


func end_round(text):
	can_click = false
	$RoundTimer.stop()
	$UI/Message.text = text
	answer_time = max(answer_time - time_less_each_round, shortest_time)
	round_number += 1
	next_round()



func update_scores():
	$UI/Scores/Scoreboard.text = str(scores)


func end_game():
	game_over = true
	$UI/Message.text = "You got " + str(scores) + " points!" + "\nClick a basket to play again"
	
func shake_basket(player):
	var basket = get_node("Baskets/" + player)
	var start = basket.position
	var tween = create_tween()
	for i in 4:
		tween.tween_property(basket, "position", start + Vector2(shake_distance, 0), 0.05)
		tween.tween_property(basket, "position", start - Vector2(shake_distance, 0), 0.05)
	tween.tween_property(basket, "position", start, 0.05)
