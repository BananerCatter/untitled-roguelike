extends Node2D
@onready var label: Label = $Label


func show_amount(amount: int) -> void:
	label.text = "+" + str(amount)

	label.pivot_offset = label.size / 2.0
	label.scale = Vector2(0.7, 0.7)

	var tween := create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		label,
		"scale",
		Vector2.ONE,
		0.2
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		self,
		"position:y",
		position.y - 28.0,
		0.9
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	tween.tween_property(
		self,
		"modulate:a",
		0.0,
		0.55
	).set_delay(0.35)

	tween.chain().tween_callback(queue_free)
