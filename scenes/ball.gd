extends RigidBody2D
@onready var player: Node2D = $"../Player"

const initial_speed = 500

var max_x_speed = initial_speed 
var max_y_speed = initial_speed 

const states = ["sticky", "bounce"]

var currentState = "sticky"

var has_hit_ceiling_after_paddle_hit = false
signal brick_broken
signal paddle_hit

var randomPos = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	linear_velocity = Vector2()
	position = Vector2(562, 323.5)
	apply_central_impulse(Vector2(initial_speed, initial_speed))

func speed_change() -> void:
	if (Vector2(max_x_speed, max_y_speed).length() <= 2000):
		max_x_speed *= 1.05
		max_y_speed *= 1.05

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	var pos = state.get_contact_collider_position(0) # ball
	var obj = state.get_contact_collider_object(0)
	if obj != null:
		speed_change()
		paddle_hit.emit()
		var relative : float = pos.x - obj.position.x
		var speed := state.linear_velocity.length()
		state.linear_velocity = Vector2.RIGHT.rotated(-funky_trans_moment(relative)) * max_x_speed

func hit_stop(duration: float = 0.03, time_scale_value: float = 0.03) -> void:
	Engine.time_scale = time_scale_value
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
			
func funky_trans_moment(x):
	return PI/2 - x * PI/240
