extends Node

@onready var world := get_parent()

var socket := WebSocketPeer.new()
var server_url := "ws://127.0.0.1:8000/ws/world/"
var Current_Player_ID := ""

var puppets := {}
var puppet_scene := preload("uid://dwm0nvfj0xdx4")

var last_sent_state: Dictionary = {}
var send_timer := 0.0
const SEND_RATE := 0.02

var reconnect_timer := 0.0
const RECONNECT_RATE := 1.0

# Sets the player ID for the manager to know who the client player is
func Set_Player_ID(id: String) -> void:
	Current_Player_ID = str(id)
	_connect()

# Once the player is spawned in this will connect the websocket and start updating the players info
func _connect() -> void:
	if Current_Player_ID == "":
		return
	var url := server_url + Current_Player_ID
	var err := socket.connect_to_url(url)
	if err != OK:
		print("World WS connect failed:", err, " url=", url)
	else:
		print("World WS connecting as", Current_Player_ID)

func _process(delta: float) -> void:
	socket.poll()
	
	var state := socket.get_ready_state()
	
	# Auto-reconnect in case of network dropping further tesing might need done
	if state == WebSocketPeer.STATE_CLOSED:
		reconnect_timer += delta
		if reconnect_timer >= RECONNECT_RATE:
			reconnect_timer = 0.0
			# Recreate peer to ensure clean reconnect
			socket = WebSocketPeer.new()
			_connect()
		return
	else:
		reconnect_timer = 0.0
	
	# Only send/receive when open
	if state != WebSocketPeer.STATE_OPEN:
		return
		
	send_timer += delta
	if send_timer >= SEND_RATE:
		send_timer = 0.0
		if last_sent_state.size() > 0:
			socket.send_text(JSON.stringify(last_sent_state))
			
	while socket.get_available_packet_count() > 0:
		var raw := socket.get_packet().get_string_from_utf8()
		var parsed = JSON.parse_string(raw)
		if typeof(parsed) != TYPE_DICTIONARY:
			continue
		
		# LEAVE event
		if parsed.get("type", "") == "leave":
			var leaver_id := str(parsed.get("id", ""))
			_remove_puppet(leaver_id)
			continue
		# normal state update
		update_puppets(parsed)

func _remove_puppet(p_id: String) -> void:
	if p_id == "" or p_id == Current_Player_ID:
		return
	if puppets.has(p_id):
		puppets[p_id].queue_free()
		puppets.erase(p_id)

# Updates the server of the user's location 
func send_player_state(state_dict: Dictionary) -> void:
	last_sent_state = state_dict

# Called on to update the puppets location and animations and spawns other players in
func update_puppets(data: Dictionary):
	if not data.has("data"):
		return
		
	var p_id := str(data["id"])
	
	if p_id == Current_Player_ID:
		return
	
	if not puppets.has(p_id):
		var p = puppet_scene.instantiate()
		p.global_position = Vector2(
			data["data"]["x"],
			data["data"]["y"]
		)
		puppets[p_id] = p
		world.add_child(p)

	puppets[p_id].update_state(
		data["data"]["x"],
		data["data"]["y"],
		data["data"]["anim"]
	)
