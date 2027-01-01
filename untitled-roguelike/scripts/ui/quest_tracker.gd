
extends Control

@onready var panel: PanelContainer = $PanelContainer
@onready var title_label: Label = $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/TitleLabel
@onready var status_label: Label = $PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/StatusLabel
@onready var quest_name_label: Label = $PanelContainer/MarginContainer/VBoxContainer/QuestNameLabel
@onready var objective_label: Label = $PanelContainer/MarginContainer/VBoxContainer/ObjectiveLabel
@onready var progress_bar: ProgressBar = $PanelContainer/MarginContainer/VBoxContainer/ProgressBar
@onready var reward_label: Label = $PanelContainer/MarginContainer/VBoxContainer/RewardLabel

func _ready() -> void:
	apply_style()
	QuestManager.quest_updated.connect(update_tracker)
	QuestManager.quest_completed.connect(update_tracker)
	update_tracker()


func apply_style() -> void:
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#252f3d")
	panel_style.border_color = Color("#52647A")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(6)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 10
	panel_style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", panel_style)

	title_label.add_theme_font_size_override("font_size", 11)
	title_label.add_theme_color_override("font_color", Color("#A0A9B8"))

	status_label.add_theme_font_size_override("font_size", 10)
	status_label.add_theme_color_override("font_color", Color("#8FAFCB"))

	quest_name_label.add_theme_font_size_override("font_size", 17)
	quest_name_label.add_theme_color_override("font_color", Color("#DCE5EF"))
	quest_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	objective_label.add_theme_font_size_override("font_size", 12)
	objective_label.add_theme_color_override("font_color", Color("#B7C4D3"))
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var background_style := StyleBoxFlat.new()
	background_style.bg_color = Color("#3A4656")
	background_style.set_corner_radius_all(4)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color("#718EAD")
	fill_style.set_corner_radius_all(4)

	progress_bar.add_theme_stylebox_override("background", background_style)
	progress_bar.add_theme_stylebox_override("fill", fill_style)
	progress_bar.custom_minimum_size.y = 9
	progress_bar.show_percentage = false

	reward_label.add_theme_font_size_override("font_size", 11)
	reward_label.add_theme_color_override("font_color", Color("#A0A9B8"))


func update_tracker(_quest: Quest = null) -> void:
	if QuestManager.active_quests.is_empty():
		visible = false
		return

	visible = true

	var quest_id = QuestManager.active_quests.keys()[0]
	var quest_state: Dictionary = QuestManager.active_quests[quest_id]
	var quest: Quest = quest_state["quest"]
	var progress: Array = quest_state["progress"]

	title_label.text = "QUEST TRACKER"
	status_label.text = "● ACTIVE"
	quest_name_label.text = quest.title

	if quest.objectives.is_empty():
		objective_label.text = "No objectives"
		progress_bar.value = 0
		progress_bar.max_value = 1
	else:
		var objective: QuestObjective = quest.objectives[0]
		var current_progress: int = progress[0]

		objective_label.text = objective.description + "\n%d / %d completed" % [
			current_progress,
			objective.required_amount
		]

		progress_bar.max_value = objective.required_amount
		progress_bar.value = current_progress

	if quest.reward_currency > 0:
		reward_label.text = "◈  REWARD   %d coins" % quest.reward_currency
	else:
		reward_label.text = "◈  REWARD   None"
