# Depracated for ws_chat.gd



extends Control
@onready var rich_text_label: RichTextLabel = %RichTextLabel
@onready var http_get: Node = %HTTP_GET
@onready var http_post: Node = %HTTP_POST
@onready var enter_text: Button = %EnterText
@onready var line_edit: LineEdit = %LineEdit


const SERVER_URL = "http://127.0.0.1:8000/"
var id = 0
var points = 10
var timer = 2
var count = 0
var last_chat: String


func _ready() -> void:
	http_get.request_finished_get.connect(_on_data_received)
	http_post.request_finished_post.connect(_on_post_received)
	
	line_edit.text_submitted.connect(_on_enter_text_key_pressed)
	enter_text.pressed.connect(_on_enter_text_button_pressed)
	
	self.visible = false

	
func _process(delta: float) -> void:
	if (self.visible):
		count += delta
	if count > timer:
		get_chat_update()
		count = 0
	


func _on_data_received(data,_id) -> void:
	if data["text"] != last_chat and data["text"] != "":
		rich_text_label.text += (data["text"] + "\n")
		last_chat = data["text"]
	pass
	
	
func _on_post_received(data) -> void:
	for item in data:
		rich_text_label.text += str(data[item]) + " "
	rich_text_label.text += "\n"
	
func _on_enter_text_key_pressed(_new_text: String) -> void:
	_on_enter_text_pressed()
func _on_enter_text_button_pressed() -> void:
	_on_enter_text_pressed()

func _on_enter_text_pressed() -> void:
	if (line_edit.text != ""):
		var get_text = line_edit.text + "\n"
		last_chat = get_text
		line_edit.text = ""
		http_post.HTTP_post_chat(SERVER_URL+"chat", get_text)

func get_chat_update() -> void:
	http_get.HTTP_get_request(SERVER_URL+"current_chat", str(id))
