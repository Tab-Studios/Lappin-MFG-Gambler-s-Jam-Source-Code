extends Control

@onready var dialogue_box: Panel = $ColorRect
@onready var dialogue_text: Label = $ColorRect/DialogueText
@onready var zaggy: TextureRect = $Zaggy
@onready var ziggy: TextureRect = $Ziggy
@onready var audio: AudioStreamPlayer = $AudioStreamPlayer

var dialoguelines: Array[String] = []
var currentline: int = 0
var dialogueup := false

func _ready() -> void:
	dialogue_box.visible = false
	zaggy.visible = false
	ziggy.visible = false

func clear():
	zaggy.visible = false
	ziggy.visible = false

func start_dialogue(lines: Array[String], chara: String, frame: int):
	dialoguelines = lines
	currentline = 0
	dialogueup = true
	clear()
	get_node(chara).visible = true
	dialogue_box.visible = true
	dialogue_text.text = dialoguelines[currentline]
	get_node(chara).texture.current_frame = frame

func _process(_delta) -> void:
	if Input.is_action_pressed("Shift"):
		dialogueup = false
		dialogue_box.visible = false
		clear()

func _input(event):
	if not dialogueup:
		return
	elif event.is_action_pressed("ui_accept"):
		advance_dialogue()
	if event.is_action_pressed("Shift"):
		dialogueup = false
		dialogue_box.visible = false
		clear()

func advance_dialogue():
	audio.play()
	if currentline < dialoguelines.size() - 1:
		currentline += 1
		dialogue_text.text = dialoguelines[currentline]
	else:
		dialogueup = false
		dialogue_box.visible = false
		clear()
