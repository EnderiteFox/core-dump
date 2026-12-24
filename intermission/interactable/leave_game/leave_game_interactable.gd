class_name LeaveGameInteractable
extends BaseClientInteractable


func interact() -> void:
	game_instance.player_manager.get_local_player().menu.leave_game()
