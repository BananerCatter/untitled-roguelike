class_name DamagePopup extends Label

signal finished(node)

func show_value(value:int, crit: bool = false) -> void:
	text = str(value)
	if crit:
		add_theme_color_override("font_color", Color(1, 0.9, 0.3))
	else:
		add_theme_color_override("font_color", Color.WHITE)
	scale = Vector2.ONE * (1.4 if crit else 1.0)
	modulate.a = 1.0
	
func play(at:Vector2) -> void:
	global_position = at
	var rise : Vector2 = at+ Vector2(randf_range(-12,12),-34)
	var t: Tween = create_tween().set_parallel()
	t.tween_property(self, "global_position", rise, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "scale" , Vector2.ONE, 0.18)
	t.tween_property(self, "modulate:a", 0.0, 0.55).set_delay(0.15)
	t.chain().tween_callback(func(): finished.emit(self))
	
