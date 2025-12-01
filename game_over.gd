extends Control

@onready var game_over: Control = $"."
@onready var trash_collected: Label = $Panel/VBoxContainer/TrashCollected

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalSignal.game_end.connect(_update_trash)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _update_trash(trashCount: int):
	trash_collected.text = "You collected "+ str(trashCount)+" can(s)!"


func _on_restart_button_pressed() -> void:
	GlobalSignal.emit_signal("restart")
	
