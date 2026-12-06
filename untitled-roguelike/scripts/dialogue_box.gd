
class_name DialogueBox
extends Control

@onready var name_label: Label = $Background/NameLabel
@onready var dialogue_text: RichTextLabel = $Background/DialogueText
@onready var continue_label: Label = $Background/ContinueLabel
@onready var choices_container: VBoxContainer = $Background/ChoicesContainer

signal choice_selected(index: int)
signal typing_completed

@export var characters_per_second: float = 35.0

var choices_visible: bool = false
var is_typing: bool = false
var typing_tween: Tween
var current_typing_speed: float = 35.0

func _ready() -> void:
	hide()
	dialogue_text.bbcode_enabled = true

func display_choices(choices: Array[String]) -> void:
	hide_choices()

	choices_visible = true
	continue_label.hide()
	choices_container.show()

	for i in range(choices.size()):
		var button := Button.new()
		button.text = choices[i]
		button.add_theme_font_override("font", preload("res://resources/dialogue/PixelPurl.ttf"))
		button.add_theme_font_size_override("font_size", 24)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_ALL

		button.pressed.connect(_on_choice_button_pressed.bind(i))

		choices_container.add_child(button)

		if i == 0:
			button.grab_focus()

func hide_choices() -> void:
	choices_visible = false

	for child in choices_container.get_children():
		choices_container.remove_child(child)
		child.queue_free()

	choices_container.hide()

func display_dialogue(character_name: String, text: String, speed: float) -> void:
	hide_choices()
	finish_typing()

	name_label.text = character_name

	var prepared := prepare_dialogue_text(text)
	dialogue_text.text = prepared["text"]
	dialogue_text.visible_characters = 0

	continue_label.show()
	show()

	current_typing_speed = speed
	start_typing(prepared["pauses"])

func start_typing(pauses: Array[Dictionary]) -> void:
	is_typing = true
	type_text_with_pauses(pauses)

func finish_typing() -> void:
	var was_typing := is_typing

	if typing_tween and typing_tween.is_running():
		typing_tween.kill()

	is_typing = false
	dialogue_text.visible_characters = -1

	if was_typing:
		typing_completed.emit()

func _on_typing_finished() -> void:
	is_typing = false
	dialogue_text.visible_characters = -1
	typing_completed.emit()

func close_dialogue() -> void:
	finish_typing()
	hide_choices()
	hide()

func _on_choice_button_pressed(index: int) -> void:
	choice_selected.emit(index)

func format_dialogue_text(text: String) -> String:
	var colors := {
		"[purple]": "[color=#B56AFF]",
		"[red]": "[color=#FF5555]",
		"[gold]": "[color=#FFD166]",
		"[cyan]": "[color=#55DDEE]",
		"[green]": "[color=#75DD75]"
	}

	for tag in colors:
		text = text.replace(tag, colors[tag])
		text = text.replace(
			tag.replace("[", "[/"),
			"[/color]"
		)

	return text

func prepare_dialogue_text(raw_text: String) -> Dictionary:
	var pause_regex := RegEx.new()
	pause_regex.compile("\\[pause(?:=([0-9]+(?:\\.[0-9]+)?))?\\]")

	var output := ""
	var pauses: Array[Dictionary] = []

	var last_end := 0
	var visible_position := 0

	for pause_match in pause_regex.search_all(raw_text):
		var segment := raw_text.substr(
			last_end,
			pause_match.get_start() - last_end
		)

		var formatted_segment := format_dialogue_text(segment)
		output += formatted_segment

		visible_position += get_visible_character_count(formatted_segment)

		var duration := 0.5

		if pause_match.get_string(1) != "":
			duration = pause_match.get_string(1).to_float()

		pauses.append({
			"position": visible_position,
			"duration": duration
		})

		last_end = pause_match.get_end()

	var final_segment := raw_text.substr(last_end)
	output += format_dialogue_text(final_segment)

	return {
		"text": output,
		"pauses": pauses
	}

func get_visible_character_count(bbcode_text: String) -> int:
	var regex := RegEx.new()
	regex.compile("\\[/?[A-Za-z][^\\]]*\\]")

	return regex.sub(bbcode_text, "", true).length()

func type_text_with_pauses(pauses: Array[Dictionary]) -> void:
	var total_characters := dialogue_text.get_total_character_count()
	var current_position := 0
	var pause_index := 0

	while current_position < total_characters:
		if not is_typing:
			return

		current_position += 1
		dialogue_text.visible_characters = current_position

		await get_tree().create_timer(
			1.0 / maxf(current_typing_speed, 1.0)
		).timeout

		if not is_typing:
			return

		while pause_index < pauses.size():
			var pause_position: int = pauses[pause_index]["position"]

			if current_position != pause_position:
				break

			var duration: float = pauses[pause_index]["duration"]
			pause_index += 1

			await get_tree().create_timer(duration).timeout

	if is_typing:
		is_typing = false
		dialogue_text.visible_characters = -1
		typing_completed.emit()
