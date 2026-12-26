extends CharacterBody3D

@export var move_speed: float=8.5
@export var max_jump_force: float=18.5
@export var charge_rate: float=20.5

var base_gravity: float=25
var current_jump_charge: float=0
var is_charging: bool= false
var has_jetpack: bool=true

func _physics_process(delta: float)-> void:
	var altitude_factor= clamp(1.0-(global_position.y/600.0),0.35,1.0)
	var current_gravity= base_gravity * altitude_factor
	
	if not is_on_floor():
		velocity.y-= current_gravity * delta
	else:
		velocity.x = move_toward(velocity.x,0,move_speed)
		has_jetpack = true
	if Input.is_action_pressed("ui_accept") and is_on_floor():
		is_charging=true
		current_jump_charge=clamp(current_jump_charge + charge_rate * delta,6.0,max_jump_force)
		scale.y = 1.0
		
	if Input.is_action_just_released("ui_accept") and is_charging:
		velocity.y = current_jump_charge
		is_charging = false
		current_jump_charge = 0.0
		scale.y = 1.0
		$JumpSound.play()
	
	if Input.is_action_just_pressed("ui_accept") and not is_on_floor() and has_jetpack:
			velocity.y= 14
			has_jetpack= false
			$JetpackSound.play()
			
	var input_dir := Input.get_axis("ui_left","ui_right" )
	if not is_on_floor():
		velocity.x = input_dir * move_speed
	
	if global_position.x > 10.0:
		global_position.x = -10.0
	elif global_position.x < -10.0:
		global_position.x = 10.0

	velocity.z=0
	global_position.z=0
	move_and_slide()
	
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and collider.get("platform_type") == 2 and is_on_floor():
					velocity.y = max_jump_force * 1.7
					$BlackholeSound.play()

		
	

	
