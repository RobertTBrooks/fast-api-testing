extends CharacterBody2D

# Very basic puppet. Just holds animations and logic to replicate where other players are
# will grow in complexity the more verity thats provided to the players.

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready():
	# Visual tint so you can tell puppets from the local player
	modulate = Color(0.7, 0.7, 1.0)

func update_state(x: float, y: float, anim: String) -> void:
	global_position = global_position.lerp(Vector2(x, y), 0.25)
	if animation_player.current_animation != anim:
		animation_player.play(anim)
