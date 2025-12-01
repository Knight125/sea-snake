extends Control

@onready var game_over: Control = $"."
@onready var trash_collected: Label = $Panel/VBoxContainer/TrashCollected
@onready var title: Label = $Panel/VBoxContainer/Title

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalSignal.game_end.connect(_update_trash)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _update_trash(trashCount: int):
	trash_collected.text = "You collected "+ str(trashCount)+" can(s)!"
	title.text = "Title: "+ _get_title(trashCount)

func _get_title(trashCount: int) -> String:
	if(trashCount == 0):
		return "Did you even try?"
	elif(trashCount == 1):
		return "One is the loneliest number...just like you"
	elif(trashCount == 2):
		return ".....The Okayest Person"
	if(trashCount < 7):
		return "Participation Award"
	if(trashCount < 10):
		return "Sea Helper"
	if(trashCount < 20):
		return "Sea Cleaner"
	if(trashCount < 30):
		return "Sea Hero"
	if(trashCount < 40):
		return "Sea King"
	if(trashCount < 50):
		return "Sea God"
	return "Did you even try?"

func _on_restart_button_pressed() -> void:
	GlobalSignal.emit_signal("restart")
	
