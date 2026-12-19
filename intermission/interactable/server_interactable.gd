class_name ServerInteractable
extends BaseClientInteractable


signal interacted(player_id: int)


func interact() -> void:
	_on_player_interacted.rpc_id(0)


@rpc("any_peer", "call_remote", "reliable")
func _on_player_interacted() -> void:
	if not game_instance.is_server:
		return
	
	interacted.emit(multiplayer.get_remote_sender_id())
