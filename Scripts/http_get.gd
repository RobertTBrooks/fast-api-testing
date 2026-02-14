extends Node
# This signal allows other nodes to 'listen' for the data
signal request_finished_get(data: Dictionary)

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	pass

func HTTP_get_request(SERVER_URL: String, id: String) -> void:
	# Create a unique node for THIS specific request
	var http_node: HTTPRequest = HTTPRequest.new()
	add_child(http_node)
	
	# Connect the signal to a handler
	
	http_node.request_completed.connect(_on_request_completed.bind(http_node, id))
	
	# Fire the request
	# Method 0 is HTTPClient.METHOD_GET
	var error = http_node.request(SERVER_URL)
	
	if error != OK:
		print("Error starting request")
		http_node.queue_free()
	http_node.timeout = 10.0

# Handle the response
func _on_request_completed(result, response_code, headers, body, http_node: HTTPRequest, id: String) -> void:
	# Make Json into a readable format for godot
	if response_code == 200:
		var json_data = JSON.parse_string(body.get_string_from_utf8())
		# Check if the data is valid before sending it out
		if json_data == null:
			json_data = {"error": "Could not parse JSON"}    
		# BROADCAST the result to the rest of the game
		print("Result: ", result)
		print("Response Code: ", response_code)
		print("Headers: ", headers)
		request_finished_get.emit(json_data, id)
		#clean up when done
	else: 
		var data = {"name" : "ERROR", "text": str(response_code)}
		request_finished_get.emit(data, id)
	http_node.queue_free()
