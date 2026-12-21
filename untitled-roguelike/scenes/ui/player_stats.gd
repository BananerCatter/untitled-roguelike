class_name StatPanel extends PanelContainer

@export var health_amount: Label
@export var damage_amount: Label
@export var defence_amount: Label
@export var vigor_amount: Label
@export var strength_amount: Label
@export var endurance_amount: Label

func _update_stats(stats:Stats)->void:
	health_amount.text = str(stats.health) + " / " +str(stats.current_max_health)
	damage_amount.text = str(stats.current_damage)
	defence_amount.text = str(stats.current_defence)
	vigor_amount.text = str(stats.max_health_level)
	strength_amount.text = str(stats.damage_level)
	endurance_amount.text = str(stats.defence_level)
	
func toggle()-> void:
	self.visible = !self.visible
