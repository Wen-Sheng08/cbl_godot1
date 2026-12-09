extends Panel

var ending_burger = AutoloadCk.end_burger
var ending_player = AutoloadCk.end_players
var time_elapsed = AutoloadCk.play_time
var cookedness = AutoloadCk.patty_state

const START_MULT := 0.1    # multiplier at cookedness 0
const PEAK_MULT := 1.4     # multiplier at cookedness 100
const BURNT_MULT := 0.3    # multiplier at cookedness 130

@export var bg_content_points := {
	"patty":30,
	"buns_top":20,
	"buns_btm":20,
	"lettuce":5
}

@onready var text_label1 = $TextureRect1/Label
@onready var text_label2 = $TextureRect2/Label
@onready var text_label3 = $TextureRect2/Label2
@onready var text_label4 = $TextureRect3/Label

var team_combos = {5:"players 1 and 2!", 6:"players 3 and 4!"}

func get_multiplier(cookedness: float) -> float:
	var c := cookedness
	if c <= 100.0:
		return remap(c, 0.0, 100.0, START_MULT, PEAK_MULT)
	return remap(c, 100.0, 130.0, PEAK_MULT, BURNT_MULT)

func _calc_burger_score():
	var score : int = 0
	for content in ending_burger:
		if content in bg_content_points:
			var multiplier = 1
			if content == "patty":
				multiplier = get_multiplier(cookedness)
			score = score + bg_content_points[content] * multiplier
	return score

func _write_scores():
	var msg:= "Burger completed by " + str(team_combos[ending_player] + " Let's see how well they did.")
	text_label1.text = msg
	
	msg = "Elapsed Time: " + str(roundf(time_elapsed))
	text_label2.text = msg
	
	msg = str(_calc_burger_score()) + " points/100 earned for the burger. Tasty!"
	text_label3.text = msg
	
	msg = "The patty was cooked around " + str(roundi(cookedness/100)) + "%."
	text_label4.text = msg
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_write_scores()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
