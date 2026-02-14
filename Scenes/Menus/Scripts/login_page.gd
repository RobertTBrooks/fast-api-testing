extends Control
@onready var get_req: Node = $HTTP_REQUEST/GET_REQ
@onready var post_req: Node = $HTTP_REQUEST/POST_REQ


@onready var UserName: LineEdit = %UserName
@onready var Password: LineEdit = %Password
@onready var login_but: Button = %LoginBut
@onready var register_but: Button = %RegisterBut
@onready var error: Label = %Error

# Handles Login and Register logic
# Has its own children HTTP manager as well "They are the children of this parent node"

const SERVER_URL = "http://127.0.0.1:8000/"

func _ready() -> void:
	# connects to the HTTP handler and connect the recieved signal to a function
	get_req.request_finished_login.connect(_on_login_received)
	post_req.request_finished_register.connect(_on_register_received)
	
	login_but.pressed.connect(_on_login_pressed)
	register_but.pressed.connect(_on_register_pressed)
	

func _process(_delta: float) -> void:
	pass

func _on_login_pressed():
	var username = UserName.text
	var password = Password.text
	get_req.HTTP_login_request(SERVER_URL+"login",username, password)
	password = ""
	
func _on_register_pressed() -> void:
	var username = UserName.text
	var password = Password.text
	post_req.HTTP_register_request(SERVER_URL+"register",username, password)
	password = ""

# After login passes sends out the data to spawn the play here
# will be working on a camra and more here now that most of the core setup is made
func _on_login_received(data) -> void:
	error.text = str(data["message"])
	if data["valid"]:
		var loged_in_username = data["user_name"]
		self.visible = false
		if (get_parent().has_method("_open_chat")) and (get_parent().has_method("spawn_player")):
			get_parent()._open_chat()
			get_parent().spawn_player(str(data["id"]), loged_in_username)

func _on_register_received(data) -> void:
	error.text = data["message"]
