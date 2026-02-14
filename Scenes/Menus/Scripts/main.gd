extends Control
@onready var login: Control = $Login
@onready var chat_manager: Control = $Chat_Manager
@onready var puppet_master: Node = %Puppet_Master
var player_scene: PackedScene = preload("uid://l6boq2vitjf6")


func _ready():
	login.visible = true

	
func _process(_delta: float) -> void:
	pass

func _open_chat() -> void:
	chat_manager.visible = true
	
# Called on by the login manager
func spawn_player(id, ursname) -> void:
	puppet_master.Set_Player_ID(id)
	chat_manager.Set_Player_ID(id)
	chat_manager.Set_Player_UN(ursname)
	var new_player = player_scene.instantiate()
	new_player.Get_Player_ID(id, true)
	new_player.Set_Username(ursname)
	add_child(new_player)
