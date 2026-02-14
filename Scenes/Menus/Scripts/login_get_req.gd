extends Node

signal request_finished_login(data: Dictionary)

func _ready() -> void:
	pass 

func _process(_delta: float) -> void:
	pass

func HTTP_login_request(SERVER_URL: String,user_name: String,password: String) -> void:
	var http_request = HTTPRequest.new()
	add_child(http_request)
	http_request.request_completed.connect(_on_login_done.bind(http_request))
	# Prepare data
	var data = {"user_name": user_name, "password": password}
	var json_query = JSON.stringify(data)
	
	# Low-level headers are required for the server to understand the format
	var headers = ["Content-Type: application/json"]
	
	http_request.request(
		SERVER_URL, 
		headers, 
		HTTPClient.METHOD_POST, 
		json_query
	)

func _on_login_done(_result, _response_code, _headers, body,http_node: HTTPRequest) -> void:
	print(_response_code)
	if (_response_code == 200):
		print("Post complete. Server says: ", body.get_string_from_utf8())
		var json_data = JSON.parse_string(body.get_string_from_utf8())
		request_finished_login.emit(json_data)
	else:
		var error_data = {"message": "Error server response: "+ str(_response_code), "valid": false}
		request_finished_login.emit(error_data)
	http_node.queue_free()
