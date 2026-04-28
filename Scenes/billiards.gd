extends Node3D
@export var ball_1_scene: PackedScene
@export var ball_2_scene: PackedScene
@export var ball_3_scene: PackedScene
@export var ball_4_scene: PackedScene
@export var ball_5_scene: PackedScene
@export var ball_6_scene: PackedScene
@export var ball_7_scene: PackedScene
@export var ball_8_scene: PackedScene
@export var ball_9_scene: PackedScene
@export var ball_10_scene: PackedScene
@export var ball_11_scene: PackedScene
@export var ball_12_scene: PackedScene
@export var ball_13_scene: PackedScene
@export var ball_14_scene: PackedScene
@export var ball_15_scene: PackedScene
@export var cue_ball_scene: PackedScene
@export var cue_scene: PackedScene

var cue
var cue_ball
var cue_angle = 0.0
var shot_in_progress = false
var pull_distance = 0.0
var is_charging = false
var max_pull = 0.4
var cue_tilt = 0
var max_tilt = 20.0
var balls =[]

func _ready() -> void:
	cue_ball = cue_ball_scene.instantiate()
	cue_ball.position = Vector3(0.0, 0.13, 0)
	add_child(cue_ball)
	
	cue = cue_scene.instantiate()
	cue.position = Vector3(0, 0.1, 0)
	add_child(cue)
	
	var ball_scenes = [
		ball_1_scene,
		ball_9_scene, ball_2_scene,
		ball_10_scene, ball_8_scene, ball_3_scene,
		ball_11_scene, ball_7_scene, ball_14_scene, ball_4_scene,
		ball_5_scene, ball_13_scene, ball_15_scene, ball_6_scene, ball_12_scene
	]
	
	var spacing = 0.059
	var rack_pos = Vector3(0, 0.11, 1.375)
	var ball_index = 0
	
	for row in range(5):
		for col in range(row + 1):
			var ball = ball_scenes[ball_index].instantiate()
			ball.position = rack_pos + Vector3(
				(col - row / 2.0) * spacing,
				0,
				row * spacing
			)
			add_child(ball)
			ball_index += 1
			balls.append(ball)

func _process(delta: float) -> void:
	_check_pockets()
	if shot_in_progress:
		if cue_ball.linear_velocity.length() < 0.01:
			shot_in_progress = false
		return
	
	if Input.is_key_pressed(KEY_A):
		cue_angle -= 1.0 * delta
	if Input.is_key_pressed(KEY_D):
		cue_angle += 1.0 * delta
	
	if Input.is_key_pressed(KEY_UP):
		cue_tilt = min(cue_tilt + 30.0 * delta, max_tilt)
	if Input.is_key_pressed(KEY_DOWN):
		cue_tilt = max(cue_tilt - 30.0 * delta, 0.0)
		
	if Input.is_key_pressed(KEY_SPACE):
		is_charging = true
		pull_distance = min(pull_distance + 0.5 * delta, max_pull)
	elif is_charging:
		is_charging = false
		shot_in_progress = true
		var shoot_dir = (cue_ball.position - cue.position).normalized()
		cue_ball.apply_central_impulse(shoot_dir * (pull_distance * 3.0))
		pull_distance = 0.0
	
	var offset = Vector3(-sin(cue_angle), 0, -cos(cue_angle)) * (0.9 + pull_distance)
	cue.position = cue_ball.position + offset
	cue.position.y = 0.17
	cue.rotation.x = deg_to_rad(cue_tilt)
	cue.rotation.y = cue_angle + deg_to_rad(180)
	
	
func _check_pockets():
	for ball in balls:
		if ball.position.y < -0.1:
			balls.erase(ball)
			ball.queue_free()
	
	if cue_ball.position.y < -0.1:
		cue_ball.queue_free()
		cue_ball = cue_ball_scene.instantiate()
		cue_ball.position = Vector3(0.0, 0.11, 0)
		add_child(cue_ball)
		shot_in_progress = false
