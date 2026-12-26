extends AnimatableBody3D

# 0 = Normal, 1 = Moving, 2 = Bouncing
var platform_type:int=0
var move_speed:float=3.5
var move_direction:float=1.0

func _ready() -> void:
	var roll= randf()
	
	if roll < 0.25 and global_position.y > 300.0:
		platform_type=1
		$AsteroidMesh.visible=false
		$SatelliteMesh.visible=true
	elif roll < 0.40 and position.y > 1000.0:
		platform_type=2
		$AsteroidMesh.visible=false
		$BlackHoleV.visible=true
		
func _physics_process(delta: float) -> void:
	if platform_type == 1:
		position.x +=move_speed * move_direction * delta
		if position.x > 6.5:
			move_direction =-1.0
		elif position.x < -6.5 :
			move_direction =1.0
		if platform_type==2:
			$BlackHoleV/ring.rotate_y(2*delta)
		
