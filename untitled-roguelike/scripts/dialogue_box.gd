class_name DialogueBox
extends Control

@onready var name_label: Label = $Background/NameLabel
@onready var dialogue_text: RichTextLabel = $Background/DialogueText
@onready var continue_label: Label = $Background/ContinueLabel
@onready var choices_container: VBoxContainer = $Background/ChoicesContainer

signal choice_selected(index: int)

var choices_visible: bool = false

func _ready() -> void:
	hide()

func display_choices(choices: Array[String]) -> void:
	hide_choices()

	choices_visible = true
	continue_label.hide()
	choices_container.show()

	for i in range(choices.size()):
		var button := Button.new()
		button.text = choices[i]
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

func display_dialogue(character_name: String, text: String) -> void:
	hide_choices()

	name_label.text = character_name
	dialogue_text.text = text

	continue_label.show()
	show()
	
func close_dialogue() -> void:
	hide_choices()
	hide()

func _on_choice_button_pressed(index: int) -> void:
	choice_selected.emit(index)
