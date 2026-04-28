extends Camera3D

var speed = 5.0
var sensitivity = 0.3
var active = false

func _input(event):
	if event is InputEventKey and event.keycode == KEY_F and event.pressed:
		active = !active
		current = active
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED if active else Input.MOUSE_MODE_VISIBLE)
	
	if active and event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * sensitivity))
		var tilt = (deg_to_rad(-event.relative.y * sensitivity))
		rotate_object_local(Vector3.RIGHT, tilt)

func _process(delta):
	if not active:
		return
	if Input.is_key_pressed(KEY_W):
		translate(Vector3(0, 0, -speed * delta))
	if Input.is_key_pressed(KEY_S):
		translate(Vector3(0, 0, speed * delta))
	if Input.is_key_pressed(KEY_A):
		translate(Vector3(-speed * delta, 0, 0))
	if Input.is_key_pressed(KEY_D):
		translate(Vector3(speed * delta, 0, 0))
