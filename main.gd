extends Node3D

@onready var player:CharacterBody3D = $Player
@onready var camera : Camera3D = $Camera3D
var platform_scene : PackedScene = preload("res://platfrom.tscn")

var highest_y: float= 0.0
var next_spawn_y: float = 5.0
var next_star_y:float= 100.0
var last_milestone : int=0
var milestone_timer:float=0
var game_started: bool=false
var game_won:bool=false
var goal_spawned:bool=false

func _ready() -> void:
	player.set_physics_process(false)
	$CanvasLayer/titlescreen.visible=true
	$CanvasLayer/MilestoneLabel.text=""
	var config =ConfigFile.new()
	if config.load("user://savegame.cfg") == OK:
		highest_y= config.get_value("score","best_height",0.0)

func _process(delta: float) -> void:
	if not game_started:
		var pulse = (sin(Time.get_ticks_msec()*0.005)+ 1.0)*0.5
		$CanvasLayer/titlescreen/USERinstr.modulate.a= lerp(0.25,1.0,pulse)
		if Input.is_action_just_pressed("ui_accept"):
			game_started = true
			$CanvasLayer/titlescreen.visible = false
			player.set_physics_process(true)
		return
	
	if game_won:
		if Input.is_action_pressed("ui_accept"):
			get_tree().reload_current_scene()
		return
	
	while next_spawn_y< highest_y + 20.0 and next_spawn_y < 1495:
		spawn_platform(next_spawn_y)
		next_spawn_y +=randf_range(3.5,5.5)
		
	if not goal_spawned and highest_y>1495:
		goal_spawned=true
		spawn_mothership()
		
	if player.global_position.y > highest_y:
		highest_y= player.global_position.y
		var config = ConfigFile.new()
		config.set_value("score","best_height",highest_y)
		config.save("user://savegame.cfg")
		
	camera.position.y= lerp(camera.position.y, player.global_position.y + 3.0,5.0 * delta)
	if player.global_position.y < -5.0:
		get_tree().reload_current_scene()
	
	while next_spawn_y< highest_y + 20.0:
		spawn_platform(next_spawn_y)
		next_spawn_y+= randf_range(3.5,5.5)
		
	var current_height = max(0,int(player.global_position.y))
	var best_height= max(0,int(highest_y))
	$CanvasLayer/AltitudeLabel.text = "Altitude: %d m | Best %d m" % [current_height,best_height]
	if player.has_jetpack:
		$CanvasLayer/JetPackLabel.text = "Jetpack: Ready"
	else:
		$CanvasLayer/JetPackLabel.text = "Jetpack: Empty"
		
	var space_progress= clamp(player.global_position.y/300.0,0.0,1.0)
	var earth_blue= Color(0.35,0.65,0.95)
	var space_black= Color(0.02,0.02,0.06)
	$WorldEnvironment.environment.background_color= earth_blue.lerp(space_black,space_progress)
	while next_star_y < highest_y + 30.0:
		for i in range(8):
			spawn_star(next_star_y + randf_range(-2.5,2.5))
		next_star_y += 5
		
	if milestone_timer > 0:
		milestone_timer-=delta
		if milestone_timer<=0:
			$CanvasLayer/MilestoneLabel.text=""
		
	if current_height>= 1000 and last_milestone <1000:
		last_milestone = 1000
		show_milestone("1,000m, Congrats!! you reached the BLACK HOLE ZONE")
	elif current_height >= 500 and last_milestone<500:
		last_milestone = 500
		show_milestone("500m,LOW EARTH ORBIT")
	elif current_height >= 250 and last_milestone <250:
		last_milestone = 250
		show_milestone("250m,KARMAN LINE! You reached outer space")
	elif current_height >= 100 and last_milestone < 100:
		last_milestone = 100
		show_milestone("100m, You Are Entering the stratosphere")
func spawn_platform(y_pos: float) -> void:
	var plat = platform_scene.instantiate()
	plat.position= Vector3(randf_range(-6.0,6.0),y_pos,0.0)
	add_child(plat)

func spawn_star(y_pos:float)->void:
	var star= MeshInstance3D.new()
	var sphere=SphereMesh.new()
	sphere.radius = randf_range(0.08,0.18)
	sphere.height = sphere.radius * 2
	star.mesh = sphere
	
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(1.0,1.0,0.8)
	mat.emission_enabled=true
	mat.emission_energy_multiplier= 2.5
	star.material_override = mat
	
	star.position=Vector3(randf_range(-28,28),y_pos,randf_range(-15,-6))
	add_child(star)
func show_milestone(message:String) -> void:
	$CanvasLayer/MilestoneLabel.text = message
	milestone_timer= 5
	$MilestoneSound.play()
	
func spawn_mothership() -> void:
	var goal=Area3D.new()
	goal.position = Vector3(0,1500,0)
	
	var mesh_inst=MeshInstance3D.new()
	var torus = TorusMesh.new()
	torus.inner_radius=3
	torus.outer_radius=4.5
	mesh_inst.mesh = torus 
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color= Color(1,0.85,.1)
	mat.emmision_enabled=true
	mat.emmision_color= Color(1,0.85,0.1)
	mat.emission_energy_multiplier = 3.0
	mesh_inst.material_override = mat
	goal.add_child(mesh_inst)
	
	var col = CollisionShape3D.new()
	var box = BoxShape3D.new()
	box.size= Vector3(8.0,2.5,4.0)
	col.shape = box
	goal.add_child(col)
	
	goal.body_entered.connect(_on_mothership_reached)
	add_child(goal)
	
func _on_mothership_reached(body: Node3D)->void:
	if body == player and not game_won:
		game_won = true
		player.set_physics_process(false)
		$CanvasLayer/VictoryScreen.visible=true
		$MilestoneSound.play()
	
	
