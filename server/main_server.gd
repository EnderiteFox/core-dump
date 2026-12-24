extends Node


signal lobby_list_updated(lobbies: Array[LobbyInfo])
signal lobby_created(lobby_info: LobbySettings)

const PORT: int = 25765
const MAX_CLIENTS: int = 10

const MIN_PORT: int = 25766
const MAX_PORT: int = 25800

const GAME_INSTANCE_SCENE: PackedScene = preload("uid://cgocrhnt6ganf")

var servers: Array[GameInstance]


func _ready() -> void:
	if DisplayServer.get_name() != "headless":
		# Not initialized on clients
		return

	var peer := ENetMultiplayerPeer.new()
	peer.create_server(PORT, MAX_CLIENTS)
	self.multiplayer.multiplayer_peer = peer


@rpc("any_peer", "call_remote", "reliable")
func create_lobby(lobby_name: String, max_players: int) -> void:
	if lobby_name.is_empty():
		push_error("Received an empty name")
		return

	if max_players < 1 or max_players > 20:
		push_error("Received a max player count of ", max_players)
		return

	var lobby_settings := LobbySettings.new()
	lobby_settings.lobby_name = lobby_name
	lobby_settings.max_players = max_players
	lobby_settings.port = get_available_port()

	var game_instance: GameInstance = GAME_INSTANCE_SCENE.instantiate()
	game_instance.lobby_settings_manager.settings = lobby_settings

	game_instance.server_ended.connect(close_lobby.bind(game_instance))

	servers.append(game_instance)
	var node := Node3D.new()
	node.add_child(game_instance)
	self.add_child(node)

	_on_lobby_created.rpc_id(multiplayer.get_remote_sender_id(), lobby_settings.to_dict())


func close_lobby(instance: GameInstance) -> void:
	var parent_node: Node3D = instance.get_parent()
	parent_node.queue_free()
	self.remove_child(parent_node)
	servers.erase(instance)


func get_available_port() -> int:
	var used_ports: Array[int]
	for server in servers:
		used_ports.append(server.get_lobby_info().port)

	var curr_port: int = MIN_PORT
	while curr_port <= MAX_PORT and curr_port in used_ports:
		curr_port += 1

	return -1 if curr_port > MAX_PORT else curr_port


@rpc("any_peer", "call_remote", "reliable")
func update_lobbies() -> void:
	var infos: Array[Dictionary]
	for lobby: GameInstance in servers:
		infos.append(get_info_from_lobby(lobby).to_dict())
	_on_lobbies_updated.rpc_id(multiplayer.get_remote_sender_id(), infos)


@rpc("authority", "call_remote", "reliable")
func _on_lobbies_updated(lobbies: Array[Dictionary]) -> void:
	var deserialized: Array[LobbyInfo] = []
	for lobby in lobbies:
		deserialized.append(LobbyInfo.from_dict(lobby))
	lobby_list_updated.emit(deserialized)


@rpc("authority", "call_remote", "reliable")
func _on_lobby_created(lobby_settings: Dictionary) -> void:
	lobby_created.emit(LobbySettings.from_dict(lobby_settings))


func get_info_from_lobby(lobby: GameInstance) -> LobbyInfo:
	var lobby_info := LobbyInfo.new()
	lobby_info.serialized_lobby_settings = lobby.lobby_settings_manager.settings.to_dict()
	lobby_info.player_count = lobby.player_manager.get_player_count()
	return lobby_info
