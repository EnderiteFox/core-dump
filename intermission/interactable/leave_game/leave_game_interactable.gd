class_name LeaveGameInteractable
extends BaseClientInteractable


func interact() -> void:
	game_instance.get_local_player().menu.leave_game()
