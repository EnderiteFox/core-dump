@abstract
class_name VoteInstance
extends Node


var game_instance: GameInstance
var votes: Dictionary[int, int]
var required_votes: int


func setup() -> void:
	game_instance.player_left.connect(_on_player_left)
	_update_required_votes()


func set_vote(player_id: int, vote_option: int) -> void:
	votes[player_id] = vote_option


func get_vote_count(vote_option: int) -> int:
	var count: int = 0
	for vote: int in votes.values():
		if vote == vote_option:
			count += 1
	return count


@abstract
func setup_vote() -> void


@abstract
func get_option_count() -> int


func _update_required_votes() -> void:
	required_votes = floori(game_instance.player_profiles.size() / 2.0)


func _on_player_left(player_id: int) -> void:
	votes.erase(player_id)
	_update_required_votes()


func _on_player_joined(_played_id: int) -> void:
	_update_required_votes()
