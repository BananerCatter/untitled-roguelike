class_name DialogueChoice
extends Resource

enum DestinationType {
	NODE,
	CHANGE_STATE,
	INTERACT,
	END
}

@export var choice_text: String = ""
@export var destination_type: DestinationType = DestinationType.NODE
@export var target_node_id: String = ""

@export_enum(
	"DEFAULT:0",
	"FIRST_MEETING:1",
	"NORMAL:2",
	"QUEST_ACCEPTED:3",
	"QUEST_COMPLETED:4"
)
var target_state: int = 0

@export var target_state_node_id: String = ""
