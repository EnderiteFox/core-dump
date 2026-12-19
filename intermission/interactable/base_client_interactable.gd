class_name BaseClientInteractable
extends Area3D


const INTERACTION_TIME: float = 1.0


@export var is_long_interaction: bool = false

@export var sprite: Sprite3D
@export var title: Label
@export var description: RichTextLabel
@export var tooltip: Sprite3D


var game_instance: GameInstance

## For how long the player has interacted with the object[br]
## If it reaches [code]INTERACTION_TIME[/code], the interaction is triggered[br]
## If [code]-1[/code], then the object was already interacted with, and will only accept interaction stops
var _interaction_time: float = 0.0


func _enter_tree() -> void:
	game_instance = GameInstance.get_current(self)


func set_title(new_title: String) -> void:
	title.text = new_title
	title.visible = not new_title.is_empty()


func set_description(new_description: String) -> void:
	description.text = new_description
	description.visible = not new_description.is_empty()


func set_texture(new_texture: Texture2D) -> void:
	if new_texture != null:
		sprite.texture = new_texture


## Interact with the object[br]
## Should only be called on the client
func interact() -> void:
	pass


## Updates the interaction time for the UI, and calls the interaction if the time is up[br]
## Should only be called on the client
func set_interaction_time(new_interaction_time: float) -> void:
	if new_interaction_time < 0.0:
		return
	
	# Do not accept more interaction once interacted with, unless it's a reset
	if new_interaction_time != 0.0 and self._interaction_time == -1:
		return
	
	self._interaction_time = new_interaction_time
	var required_interaction_time: float = INTERACTION_TIME if is_long_interaction else 0.0
	if self._interaction_time > required_interaction_time:
		self.interact()
		self._interaction_time = -1


func get_interaction_time() -> float:
	return self._interaction_time
