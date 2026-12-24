class_name ChatManager
extends Node


signal client_message_received(message: String)

@export var game_instance: GameInstance


## Sends a raw message to all players[br]
## Server-side only
func broadcast_message(message: String) -> void:
	_broadcast_message.rpc(message)


## Called when a message is received by the client[br]
## Client-side only
@rpc("authority", "call_remote", "reliable")
func _broadcast_message(message: String) -> void:
	client_message_received.emit(message)


## Sends a message as the local player to the server[br]
## Client-side only
func send_player_message(message: String) -> void:
	_send_player_message.rpc_id(0, message)


## Sends a message received from a player[br]
## Must be called as an RPC[br]
## Server-side only
@rpc("any_peer", "call_remote", "reliable")
func _send_player_message(message: String) -> void:
	if not game_instance.is_server:
		return

	var peer_id: int = self.multiplayer.get_remote_sender_id()

	if not peer_id in game_instance.player_manager.player_profiles:
		return

	var player_name: String = game_instance.player_manager.player_profiles[peer_id].username

	broadcast_message(player_name + ": " + message.replace("[", "[lb]"))
