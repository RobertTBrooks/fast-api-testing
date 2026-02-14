extends Control

@onready var rich_text_label: RichTextLabel = %RichTextLabel
@onready var enter_text: Button = %EnterText
@onready var line_edit: LineEdit = %LineEdit

var socket := WebSocketPeer.new()
var server_url := "ws://127.0.0.1:8000/ws/chat/"  # change to your chat ws route

var Current_Player_ID := ""  # set this from your login/player id
var player_un: String = "None"

var outgoing_queue: Array[String] = []
var send_timer := 0.0
const SEND_RATE := 0.05

func Set_Player_ID(id: String) -> void:
	Current_Player_ID = str(id)
	var err := socket.connect_to_url(server_url + Current_Player_ID)
	if err != OK:
		print("Chat WebSocket connect failed:", err)
	else:
		print("Chat WS connecting as", Current_Player_ID)

func Set_Player_UN(_username: String) -> void:
	player_un = _username

func _ready() -> void:
	line_edit.text_submitted.connect(_on_enter_text_key_pressed)
	enter_text.pressed.connect(_on_enter_text_button_pressed)
	self.visible = false

func _process(delta: float) -> void:
	if visible and player_un != "None":
		socket.poll()
		var st := socket.get_ready_state()
		# Print state changes only (no spam)
		if not has_meta("last_state"):
			set_meta("last_state", -999)
		if int(get_meta("last_state")) != st:
			set_meta("last_state", st)
			match st:
				WebSocketPeer.STATE_CONNECTING:
					print("Chat WS: CONNECTING")
				WebSocketPeer.STATE_OPEN:
					print("Chat WS: OPEN")
				WebSocketPeer.STATE_CLOSING:
					print("Chat WS: CLOSING")
				WebSocketPeer.STATE_CLOSED:
					print("Chat WS: CLOSED code=", socket.get_close_code(), " reason=", socket.get_close_reason())
		# send messages at a rate (same pattern as your puppet master)
		send_timer += delta
		if send_timer >= SEND_RATE:
			send_timer = 0.0
			if outgoing_queue.size() > 0 and socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
				var msg = outgoing_queue.pop_front()
				socket.send_text(msg)
		# receive messages
		while socket.get_available_packet_count() > 0:
			var raw := socket.get_packet().get_string_from_utf8()
			_handle_incoming(raw)

func _handle_incoming(raw: String) -> void:
	# If your server sends JSON, parse it. If it sends plain text, just display it.
	var parsed = JSON.parse_string(raw)

	if typeof(parsed) == TYPE_DICTIONARY:
		# expected examples:
		# {"type":"chat","id":"123","text":"hello"}
		# {"type":"history","messages":[...]}
		var chat_type := str(parsed.get("type", "chat"))

		if chat_type == "history":
			var messages = parsed.get("messages", [])
			for m in messages:
				if typeof(m) == TYPE_DICTIONARY and m.has("text"):
					rich_text_label.text += str(m["text"]) + "\n"
			return

		if chat_type == "chat":
			var from_user := str(parsed.get("username", "???"))
			var text := str(parsed.get("text", ""))
			rich_text_label.text += "%s : %s\n" % [from_user, text]
			return


		# fallback: show whole dict
		rich_text_label.text += str(parsed) + "\n"
	else:
		# plain text fallback
		if raw.strip_edges() != "":
			rich_text_label.text += raw + "\n"

func _on_enter_text_key_pressed(_new_text: String) -> void:
	_on_enter_text_pressed()

func _on_enter_text_button_pressed() -> void:
	_on_enter_text_pressed()

func _on_enter_text_pressed() -> void:
	if line_edit.text == "":
		return
	if socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		print("Chat WS not open yet.")
		return

	var text := line_edit.text
	line_edit.text = ""
	
	# Build payload (JSON) so your backend can route it
	var payload := {
		"type": "chat",
		"username": player_un,
		"id": Current_Player_ID,
		"text": text
	}
	outgoing_queue.append(JSON.stringify(payload))
