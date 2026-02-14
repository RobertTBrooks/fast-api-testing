extends CharacterBody2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
var anim := "idle"
var player_id := ""
var my_username: String

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var puppet_master := get_parent().get_node("Puppet_Master")

# Just sets data. Might update and combine them to gether im sure ill add more
func Get_Player_ID(id: String, isPlayer: bool) -> void:
	if isPlayer:
		player_id = str(id)
func Set_Username(ursname: String) -> void:
	my_username = ursname
func Get_Username() -> String:
	return my_username

func _physics_process(delta: float):
	movement(delta)
	update_animation()
	send_state()

func update_animation() -> void:
	# State machine will be built later on once I plan out the full animation scope
	if velocity.length() > 0 and anim != "walk":
		anim = "walk"
		animation_player.play(anim)
	elif velocity.length() == 0 and anim != "idle":
		anim = "idle"
		animation_player.play(anim)


# Sends updated location for the server to broadcast
func send_state() -> void:
	if player_id == "":
		return
	var state = {
		"id": player_id,
		"x": global_position.x,
		"y": global_position.y,
		"anim": anim
	}
# Puppet master holds the websocket for player updates including the player.
# Might need to upgrade it more in the future
	puppet_master.send_player_state(state)


# Super basic movment will update soon based off the game style
func movement(delta) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
