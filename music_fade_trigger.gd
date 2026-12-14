extends Area3D

@onready var bgm: AudioStreamPlayer = $"../BGM"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_body_shape_entered(_body_rid: RID, _body: Node3D, _body_shape_index: int, _local_shape_index: int) -> void:
	var tween = create_tween()
	tween.tween_property(bgm, "volume_db", -80.0, 5.0)
	await tween.finished
	bgm.stop()
