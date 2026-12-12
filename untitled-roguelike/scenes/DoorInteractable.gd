class_name DoorInteractable
extends Interactable

var room: Node2D
var direction: String

func interact(interacting_player: Player) -> void:
	if room == null:
		return

	if room.locked_doors.has(direction):
		if not interacting_player.use_small_key():
			print("You don't have any small keys!")
			return

		room.unlock_door(direction)
		print("Door unlocked!")
		return

	room.open_door(direction)
