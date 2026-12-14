extends Control

@onready var audio: AudioStreamPlayer = $AudioStreamPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	audio.play()
	await audio.finished
	Global.speedrun_time = 0
	get_tree().change_scene_to_file("res://titlescreen.tscn")

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("Shift"):
		Global.speedrun_time = 0
		get_tree().change_scene_to_file("res://titlescreen.tscn")
