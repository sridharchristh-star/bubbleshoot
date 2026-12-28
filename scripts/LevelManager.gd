

extends Node

signal levels_loaded(levels: Array)
signal level_loaded(level_data: Dictionary)
signal level_load_failed(message: String)
signal progress_updated(progress: Dictionary)

var levels: Array = []
var current_level: Dictionary = {}
var player_progress: Dictionary = {}


func fetch_levels() -> bool:
	var response: Dictionary = await APIClient.get_levels()

	if not response.get("success", false):
		level_load_failed.emit(
			str(response.get("error", "Unable to load levels"))
		)
		return false

	var data = response.get("data", {})

	if data is Dictionary:
		levels = data.get("levels", [])
	elif data is Array:
		levels = data
	else:
		levels = []

	levels_loaded.emit(levels)
	return true


func fetch_level(level_id: int) -> bool:
	var response: Dictionary = await APIClient.get_level(level_id)

	if not response.get("success", false):
		level_load_failed.emit(
			str(response.get("error", "Unable to load level"))
		)
		return false

	var data = response.get("data", {})

	# Accept either a direct level object or {"level": {...}}.
	if data is Dictionary and data.has("level"):
		data = data["level"]

	if not data is Dictionary:
		level_load_failed.emit("Invalid level response")
		return false

	current_level = data
	level_loaded.emit(current_level)
	return true


func fetch_player_progress() -> bool:
	var response: Dictionary = await APIClient.get_progress()

	if not response.get("success", false):
		return false

	var data = response.get("data", {})

	if data is Dictionary:
		player_progress = data
		progress_updated.emit(player_progress)
		return true

	return false


func get_current_level_id() -> int:
	return int(current_level.get("id", 0))


func get_level_configuration() -> Dictionary:
	return current_level


func is_level_unlocked(level_data: Dictionary) -> bool:
	return bool(level_data.get("unlocked", false))


func submit_level_completion(
	score: int,
	shots_used: int
) -> Dictionary:

	var level_id := get_current_level_id()

	if level_id <= 0:
		return {
			"success": false,
			"error": "No level is currently loaded"
		}

	var response: Dictionary = await APIClient.submit_level_completion(
		level_id,
		score,
		shots_used
	)

	if response.get("success", false):
		var data = response.get("data", {})

		if data is Dictionary:
			player_progress = data
			progress_updated.emit(player_progress)

	return response
