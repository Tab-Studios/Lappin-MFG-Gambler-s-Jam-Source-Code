extends CharacterBody3D

# Note to self: Behave variable fixes every problem in the entire game. If there is a bug, try using the behave variable somehow.

const SPEED = 15.0
const LAUNCH = 10
const JUMP_VELOCITY = 7
@onready var pivot: Node3D = $BEHAVE/Cameron
@onready var behave: Node3D = $BEHAVE
@onready var anim: AnimatedSprite3D = $Model
@onready var hitbox: CollisionShape3D = $CollisionShape3D
@onready var sound: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var dialogue_box: Control = $"../CanvasLayer/DialogueBox"
@onready var camera_3d: Camera3D = $BEHAVE/Cameron/SpringArm3D/Camera3D
@onready var bgm: AudioStreamPlayer = $"../BGM"
@export var sensitivity := 0.25
var rot := "b"
var animstate := "idle"
const STANDBOX := 2.1708984375
const BALLBOX := 1.1
const STANDY := 0.17
const BALLY := -0.5
const JUMPSFX := preload("uid://cy2aooam6apua")
const BOUNCESFX := preload("uid://dkc873veskxqx")
const SLAMSFX := preload("uid://dq7viqr4fepky")
const SLAMFORCE := -10
var slamming := false
var thrusting := false

@onready var canvas_layer: CanvasLayer = $"../CanvasLayer"

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	anim.position.y = STANDY
	camera_3d.current = false
	await get_tree().process_frame
	camera_3d.current = true
	get_tree().paused = true
	Global.speedrun_time = 0
	canvas_layer.time = "0.00"
	canvas_layer.update_ui()
	dialogue_box.start_dialogue([
		"Hey guys!!", 
		"It's me, Zaggy.",
		"Now, NORMALLY I'd have a whole ASSORTMENT of machinations for you blow through...",
		"...and, for that matter, I'd normally look a deal less stiff...",
		"...but GOD forgot to make us until THEY only had less than two days left...!",
		"So...",
		"The full game will have to wait.",
		"But I'm still going to harm you greatly! (It's gonna be VERY tricky!)",
		"Mwahahaha!",
		"Mwaha...",
		"Ha...",
		"I wish I was complete..."] as Array[String], "Zaggy", 0)
	while dialogue_box.dialogueup == true:
		await get_tree().process_frame
	dialogue_box.start_dialogue([
		"Zaggy what"] as Array[String], "Ziggy", 0)
	while dialogue_box.dialogueup == true:
		await get_tree().process_frame
	dialogue_box.start_dialogue([
		"Oh my GAWD! At least use proper punctuation, geez..."] as Array[String], "Zaggy", 0)
	while dialogue_box.dialogueup == true:
		await get_tree().process_frame
	get_tree().paused = false
	bgm.play()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		behave.rotate_y(deg_to_rad(-event.relative.x * sensitivity))
		pivot.rotate_x(deg_to_rad(-event.relative.y * sensitivity))
		pivot.rotation.x = clamp(pivot.rotation.x, deg_to_rad(-45), deg_to_rad(45))
	if event is InputEventKey and event:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("Left", "Right", "Forward", "Backward")
	var direction := (behave.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	# 2D rotation code
	anim.flip_h = false
	var rotcode = wrap(round(rad_to_deg(behave.global_rotation.y - anim.global_rotation.y) / 90.0),-2,2)
	if rotcode == 0:
		rot = "b"
	elif rotcode == 1:
		rot = "s"
	elif abs(rotcode) == 2: # Both 2 and -2
		rot = "f"
	elif rotcode == -1:
		rot = "s"
		anim.flip_h = true
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("Jump") and (is_on_floor() or (Input.is_action_pressed("ui_up")) and OS.has_feature("editor")):
		velocity.y = JUMP_VELOCITY
		sound.stream = JUMPSFX
		sound.play()
		animstate = "ball"
		anim.play(animstate + rot)
	if is_on_floor() and velocity.y == 0:
		if thrusting == true:
			thrusting = false
		if slamming == false:
			animstate = "idle"
			anim.play(animstate + rot)
		else:
			slamming = false
			sound.stream = BOUNCESFX
			sound.play()
			if direction:
				velocity.y = JUMP_VELOCITY / 1.5
				velocity.x += direction.x * LAUNCH
				velocity.z += direction.z * LAUNCH
				thrusting = true
			else:
				velocity.y = JUMP_VELOCITY * 1.5
	if Input.is_action_just_pressed("Shift") and animstate == "ball":
		if velocity.y > SLAMFORCE:
			velocity.y = SLAMFORCE
		else:
			velocity.y += SLAMFORCE
		slamming = true
		sound.stream = SLAMSFX
		sound.play()
		
	if direction:
		if thrusting == false:
			velocity.x += direction.x * SPEED
			velocity.z += direction.z * SPEED
	if direction != Vector3.ZERO and input_dir.round() == input_dir:
		anim.rotation.y = atan2(-direction.x, -direction.z)
	elif direction != Vector3.ZERO:
		input_dir = Input.get_vector("null", "null", "Forward", "Backward")
		direction = (behave.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		anim.rotation.y = atan2(-direction.x, -direction.z)
	if thrusting == false:
		velocity.x = velocity.x / 2
		velocity.z = velocity.z / 2
	
	if animstate == "ball":
		hitbox.shape.height = BALLBOX
		if anim.frame != 0:
			anim.position.y = BALLY
		anim.scale.x = randf_range(0.97, 1.03)
		anim.scale.y = randf_range(0.97, 1.03)
		hitbox.position.y = (BALLBOX - STANDBOX) / 2.0
	else:
		hitbox.shape.height = STANDBOX
		anim.position.y = STANDY
		hitbox.position.y = 0.0
		anim.scale = Vector3.ONE
	
	if position.y < -2: # Death aeroplane
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().change_scene_to_file("res://deathscreen.tscn")
		return
	
	if Input.is_action_pressed("ui_down") and OS.has_feature("editor"):
		velocity.y += float(Input.is_action_pressed("Jump")) * 1.2
		velocity.x = velocity.x * 2
		velocity.z = velocity.z * 2
	
	move_and_slide()

func _on_secret_grass_trigger_body_entered(_body: Node3D) -> void:
	get_tree().paused = true
	dialogue_box.start_dialogue([
		"Do you ever wonder", 
		"what it would feel like",
		"to fall forever?"] as Array[String], "Zaggy", 1)
	while dialogue_box.dialogueup == true:
		await get_tree().process_frame
	get_tree().quit()
