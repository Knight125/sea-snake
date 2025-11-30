extends Control
class_name UI

@onready var score: Label = $HBoxContainer/Score

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalSignal.update_score.connect(update_score)

func update_score(snake_length: int):
	score.text = "score: " + str(snake_length)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
