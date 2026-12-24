class_name PlayerManager
extends Node


@export var game_instance: GameInstance
@export var players: Node3D

var player_profiles: Dictionary[int, PlayerProfile]


## Called when the player profile list is received[br]
## Client-side only
@rpc("authority", "call_remote", "reliable")
func _on_profile_list_received(profile_list: Dictionary[int, Dictionary]) -> void:
	player_profiles.clear()
	for peer_id: int in profile_list:
		player_profiles[peer_id] = PlayerProfile.from_dict(profile_list[peer_id])


## Synchronizes the player profile list with a clients[br]
## Server-side only
func send_profile_list() -> void:
	var serialized_profiles: Dictionary[int, Dictionary]
	for profile_peer_id: int in player_profiles:
		serialized_profiles[profile_peer_id] = player_profiles[profile_peer_id].to_dict()
	_on_profile_list_received.rpc(serialized_profiles)


## Instantiates a player[br]
## Server-side only
func add_player(player_id: int, player_profile: PlayerProfile) -> void:
	const player_scene: PackedScene = preload("uid://nayrdjp0c8eh")
	var player: Player = player_scene.instantiate()
	player.player_id = player_id
	player.name = str(player_id)
	player.position = game_instance.intermission_level.spawn_point.global_position
	players.add_child(player)

	player_profiles[player_id] = player_profile

	# Synchronize items with the player
	game_instance.item_manager.synchronize_with_peer(player_id)

	# Send player joined message
	game_instance.chat_manager.broadcast_message("[color=green]" + player_profile.username + " joined the game[/color]")


## Removed a player[br]
## Server-side only
func remove_player(player_id: int) -> void:
	if players.has_node(str(player_id)):
		var player: Player = players.get_node(str(player_id))
		player.leaving_game.emit()
		player.queue_free()
		players.remove_child(player)

	if player_id in player_profiles:
		var player_profile: PlayerProfile = player_profiles[player_id]
		game_instance.chat_manager.broadcast_message("[color=red]" + player_profile.username + " left the game[/color]")
		player_profiles.erase(player_id)
	
	assert(players.get_child_count() == player_profiles.size())

	if get_player_count() == 0:
		game_instance.end_server()


## Returns the local player[br]
## On the server, returns null
func get_local_player() -> Player:
	if game_instance.is_server:
		return null

	var local_players: Array[Node] = players.get_children().filter(
			func(player: Player) -> bool:
				return player.is_local
	)
	if local_players.is_empty():
		push_error("Tried to get local player, but there was no player")
		return null
	elif local_players.size() > 1:
		push_error("Tried to get local player, but there was multiple")
		return null
	else:
		return local_players[0] as Player


## Returns the number of players in the game
func get_player_count() -> int:
	return players.get_child_count()
