class_name MultiplayerManager
extends Node


signal player_joined(player_id: int)
signal player_left(player_id: int)

@export var game_instance: GameInstance

var pending_profiles: Dictionary[int, PlayerProfile]


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		# Dedicated server
		var peer := ENetMultiplayerPeer.new()
		var mult: MultiplayerAPI = SceneMultiplayer.new()
		peer.create_server(game_instance.lobby_settings_manager.settings.port)
		mult.multiplayer_peer = peer
		mult.auth_timeout = 3
		mult.auth_callback = _authenticate_peer
		mult.peer_connected.connect(_on_peer_connected)
		mult.peer_disconnected.connect(_on_peer_disconnected)
		get_tree().set_multiplayer(mult, game_instance.get_parent().get_path())
	else:
		# Client
		var peer := ENetMultiplayerPeer.new()
		peer.create_client(Settings.server_ip, game_instance.lobby_settings_manager.settings.port)
		game_instance.multiplayer.multiplayer_peer = peer
		game_instance.multiplayer.auth_callback = func(): pass
		game_instance.multiplayer.peer_authenticating.connect(_authenticate_client)


func _exit_tree() -> void:
	if game_instance.is_server:
		get_tree().set_multiplayer(null, game_instance.get_parent().get_path())


func _authenticate_peer(peer_id: int, payload: PackedByteArray) -> void:
	var auth_data: Dictionary = JSON.parse_string(payload.get_string_from_utf8())
	var player_profile := PlayerProfile.from_dict(auth_data)
	pending_profiles[peer_id] = player_profile

	self.multiplayer.complete_auth(peer_id)


func _authenticate_client(peer_id: int) -> void:
	var player_profile := PlayerProfile.new()
	player_profile.username = Settings.username
	player_profile.level = 1
	self.multiplayer.send_auth(1, JSON.stringify(player_profile.to_dict()).to_utf8_buffer())
	self.multiplayer.complete_auth(peer_id)


func _on_peer_connected(peer_id: int) -> void:
	if game_instance.player_manager.get_player_count() >= game_instance.lobby_settings_manager.settings.max_players:
		disconnect_player(peer_id, "Max players reached")
		return

	# Add the player to the game
	game_instance.player_manager.add_player(peer_id, pending_profiles[peer_id])
	pending_profiles.erase(peer_id)

	# Synchronize profiles with players
	game_instance.player_manager.send_profile_list()
	player_joined.emit(peer_id)


func _on_peer_disconnected(peer_id: int) -> void:
	player_left.emit(peer_id)
	game_instance.player_manager.remove_player(peer_id)


## Called when the client is disconnected[br]
## [code]reason[/code] is the reason given by the server[br]
## Client-side only
@rpc("authority", "call_remote", "reliable")
func _on_disconnection(reason: String) -> void:
	var lobby_menu_scene: PackedScene = load("uid://bf3ph1ps23j8b")
	var lobby_menu: LobbyMenu = lobby_menu_scene.instantiate()
	lobby_menu.disconnection_reason = reason
	get_tree().change_scene_to_node(lobby_menu)


## Disconnects the player from the server, with a message[br]
## Server-side only
func disconnect_player(peer_id: int, reason: String) -> void:
	_on_disconnection.rpc_id(peer_id, reason)
