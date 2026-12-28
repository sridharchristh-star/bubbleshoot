

extends Node

signal request_finished(success: bool, data: Variant)

# Replace this with your deployed FastAPI URL.
const BASE_URL = "https://YOUR-BACKEND.onrender.com"

var access_token: String = ""
var http_request: HTTPRequest


func _ready() -> void:
	http_request = HTTPRequest.new()
	add_child(http_request)


func set_token(token: String) -> void:
	access_token = token


func get_levels() -> Dictionary:
	return await _request("GET", "/api/v1/levels")


func get_level(level_id: int) -> Dictionary:
	return await _request("GET", "/api/v1/levels/%d" % level_id)


func get_progress() -> Dictionary:
	return await _request("GET", "/api/v1/progress")


func submit_level_completion(
	level_id: int,
	score: int,
	shots_used: int
) -> Dictionary:
	var payload := {
		"level_id": level_id,
		"score": score,
		"shots_used": shots_used
	}

	return await _request(
		"POST",
		"/api/v1/progress/complete",
		payload
	)


func login(email: String, password: String) -> Dictionary:
	var payload := {
		"email": email,
		"password": password
	}

	return await _request(
		"POST",
		"/api/v1/auth/login",
		payload
	)


func _request(
	method: String,
	endpoint: String,
	payload: Dictionary = {}
) -> Dictionary:

	var headers := PackedStringArray([
		"Content-Type: application/json"
	])

	if access_token != "":
		headers.append("Authorization: Bearer " + access_token)

	var http_method := HTTPClient.METHOD_GET

	match method:
		"POST":
			http_method = HTTPClient.METHOD_POST
		"PUT":
			http_method = HTTPClient.METHOD_PUT
		"DELETE":
			http_method = HTTPClient.METHOD_DELETE
		"GET":
			http_method = HTTPClient.METHOD_GET

	var body := ""

	if not payload.is_empty():
		body = JSON.stringify(payload)

	var error := http_request.request(
		BASE_URL + endpoint,
		headers,
		http_method,
		body
	)

	if error != OK:
		return {
			"success": false,
			"error": "Unable to start HTTP request: " + str(error)
		}

	var result = await http_request.request_completed

	var response_code: int = result[1]
	var response_body: PackedByteArray = result[3]

	if response_code < 200 or response_code >= 300:
		return {
			"success": false,
			"status_code": response_code,
			"error": response_body.get_string_from_utf8()
		}

	var response_text := response_body.get_string_from_utf8()
	var response_data = JSON.parse_string(response_text)

	if response_data == null:
		return {
			"success": true,
			"data": {}
		}

	return {
		"success": true,
		"data": response_data
	}
