class_name DialogueChoice
extends Resource

enum DestinationType {
	NODE,
	CHANGE_STATE,
	INTERACT,
	END,
	MERCHANT_ACTION,
	ACCEPT_QUEST
}

enum MerchantAction {
	OPEN_BUY,
	OPEN_SELL,
	BUY_ITEM,
	SELL_ITEM,
	NEXT_PAGE,
	PREVIOUS_PAGE,
	BACK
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

@export_group("Quest Settings")
@export var quest: Quest

@export_group("Merchant Settings")
@export var merchant_action: MerchantAction = MerchantAction.OPEN_BUY
@export var merchant_item: Item
