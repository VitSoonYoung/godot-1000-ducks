extends Node3D

@onready var mm_i: MultiMeshInstance3D = $MultiMeshInstance3D
@onready var mm := mm_i.multimesh
@onready var label: RichTextLabel = $CanvasLayer/Label
@onready var button_add_duck: Button = $CanvasLayer/ButtonAddDuck

const MAX_DUCKS := 2000
const GRAVITY := Vector3.DOWN * 9.8

var duck_count := 0
var duck_bodies: Array[RID] = []

var shape

func _ready():
	mm.instance_count = MAX_DUCKS
	button_add_duck.pressed.connect(add_duck)
	
	shape = PhysicsServer3D.sphere_shape_create()
	PhysicsServer3D.shape_set_data(shape, 0.4)
	

func _physics_process(_delta):
	for i in duck_count:
		var body := duck_bodies[i]
		var t = PhysicsServer3D.body_get_state(
			body,
			PhysicsServer3D.BODY_STATE_TRANSFORM
		)
		mm.set_instance_transform(i, t)

func add_duck():
	for i in range(100):
		_add_duck()



func _add_duck():
	if duck_count >= MAX_DUCKS:
		return

	var body := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_RIGID)
	PhysicsServer3D.body_set_space(body, get_world_3d().space)
	PhysicsServer3D.body_set_param(
		body,
		PhysicsServer3D.BODY_PARAM_GRAVITY_SCALE,
		1.0
	)

	#var shape := PhysicsServer3D.capsule_shape_create()
	#PhysicsServer3D.shape_set_data(shape, Vector2(0.35, 0.6))

	PhysicsServer3D.body_add_shape(body, shape, Transform3D.IDENTITY)

	var t := Transform3D.IDENTITY
	t.origin = Vector3(randf_range(-6, 6), 15, randf_range(-6, 6))
	PhysicsServer3D.body_set_state(
		body,
		PhysicsServer3D.BODY_STATE_TRANSFORM,
		t
	)

	duck_bodies.append(body)
	mm.set_instance_transform(duck_count, t)
	duck_count += 1

func _on_timer_timeout():
	var fps := Engine.get_frames_per_second()
	label.text = "%d FPS | %d Ducks" % [fps, duck_count]
