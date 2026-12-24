class_name GameInstance
extends Node3D


signal server_ended

@onready var intermission_level: IntermissionLevel = %Intermission

@export var item_manager: ItemManager
@export var value_modifier_manager: ValueModifierManager
@export var chat_manager: ChatManager
@export var player_manager: PlayerManager
@export var multiplayer_manager: MultiplayerManager
@export var game_progress_manager: GameProgressManager
@export var lobby_settings_manager: LobbySettingsManager

var is_server: bool


func _ready() -> void:
	is_server = DisplayServer.get_name() == "headless"


## Searches up in the node tree to find the game instance from the calling node
static func get_current(caller: Node) -> GameInstance:
	var parent: Node = caller
	while parent != null and parent is not GameInstance:
		parent = parent.get_parent()

	if parent == null:
		push_error("Tried to get game instance but did not find it in parent nodes")
		return null

	return parent


## Ends the server[br]
## Server-side only
func end_server() -> void:
	server_ended.emit()
