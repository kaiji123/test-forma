extends Node3D

var cam := Camera3D.new()
var mats := {}
var folder := OS.get_executable_path().get_base_dir()
var bench := "--bench" in OS.get_cmdline_user_args()
var shot := "--shot" in OS.get_cmdline_user_args()
var times: Array[int] = []
var last := 0
var step := 0
var load_us := 0
var build_us := 0
var calls := 0
var triangles := 0
var route := true
var t := 0.0
var palette := ["e7c19d","f5dab0","b4d7da","e68d6c","7eacc3","f8b285"]

func paint(color):
	if not mats.has(color):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(color)
		m.roughness = 0.82
		mats[color] = m
	return mats[color]

func box(pos, size, color):
	var mesh = BoxMesh.new()
	mesh.size = size
	var obj = MeshInstance3D.new()
	obj.mesh = mesh
	obj.material_override = paint(color)
	add_child(obj)
	obj.position = pos

func _ready():
	var start = Time.get_ticks_usec()
	var layout = JSON.parse_string(FileAccess.get_file_as_string(folder+"/layout.json"))
	var designs = []
	for i in 24:
		var bytes = FileAccess.get_file_as_bytes(folder+"/data/%d.glb" % i)
		var doc = GLTFDocument.new()
		var state = GLTFState.new()
		if doc.append_from_buffer(bytes,"",state) != OK:
			get_tree().quit(2)
			return
		var model = doc.generate_scene(state)
		designs.append(model.find_children("*","MeshInstance3D",true,false)[0].mesh)
		model.free()
	load_us = Time.get_ticks_usec()-start
	add_child(cam)
	cam.fov = 61
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("f6ccac")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d4e5ff")
	env.ambient_light_energy = 0.73
	env.fog_enabled = true
	env.fog_density = 0.004
	env.fog_light_color = Color("fad9c4")
	cam.environment = env
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-42,-32,0)
	sun.light_energy = 1.45
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 95
	box(Vector3(0,-0.55,0),Vector3(480,0.5,480),"2488a0")
	box(Vector3(0,-0.2,0),Vector3(134,0.4,134),"354458")
	for i in range(-5,6):
		box(Vector3(i*13,0.015,0),Vector3(0.085,0.01,131),"ffc576")
		box(Vector3(0,0.015,i*13),Vector3(131,0.01,0.085),"ffc576")
	for k in 100:
		var idx = (k*17+3)%24
		var c = Vector3((k%10-4.5)*13,0,(floori(k/10.0)-4.5)*13)
		var w = layout[idx][0]
		var h = layout[idx][1]
		box(c+Vector3.UP*0.1,Vector3(9.7,0.2,8.5),"a8afb0")
		var obj = MeshInstance3D.new()
		obj.mesh = designs[idx]
		obj.material_override = paint(palette[(k*7+k/10 as int)%6])
		add_child(obj)
		obj.rotation.x = PI/2
		obj.position = c+Vector3.UP*(h/2+0.2)
		box(obj.position,Vector3(w-0.1,h-0.1,4.42),"163856")
		box(c+Vector3.UP*(h+0.3),Vector3(w+0.3,0.2,5.1),"395166")
		box(c+Vector3(-1,h+0.8,0),Vector3(2,0.85,1.6),"8b9ba2")
		box(c+Vector3(0,0.88,2.48),Vector3(1.25,1.4,0.22),"214456")
		box(c+Vector3(0,1.73,2.84),Vector3(2.45,0.16,1.2),"ffac48")
		for side in [-1,1]:
			var base = c+Vector3(side*4.08,0,3.36)
			box(base+Vector3.UP*0.85,Vector3(0.22,1.35,0.22),"704633")
			box(base+Vector3.UP*1.97,Vector3(1.22,1.65,1.19),"398c70")
	build_us = Time.get_ticks_usec()-start
	fly(0)
	if not bench and not shot:
		var label = Label.new()
		label.text = "  HARBOR GRID     /     "+folder.get_file()+"     •     Space   Free flight     WASD   Move     Q/E   Height     Arrows   Look     Esc   Exit  "
		label.position = Vector2(20,20)
		label.add_theme_stylebox_override("normal", panel())
		add_child(label)

func panel():
	var style = StyleBoxFlat.new()
	style.bg_color = Color("14273de6")
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	return style

func fly(f):
	cam.position = Vector3(sin(f*TAU)*26,21+7*cos(f*TAU),69-f*126)
	cam.look_at(cam.position+Vector3(11*cos(f*TAU),-13,-24))

func _input(e):
	if e.is_action_pressed("ui_cancel"):
		get_tree().quit()
	if e is InputEventKey and e.pressed and e.keycode==KEY_SPACE:
		route = not route

func axis(a,b):
	return int(Input.is_key_pressed(a))-int(Input.is_key_pressed(b))

func _process(dt):
	if shot:
		fly(0.21)
		if step==8:
			get_viewport().get_texture().get_image().save_png(folder+"/view.png")
			get_tree().quit()
		step+=1
		return
	if not bench:
		if route:
			t = fmod(t+dt/22,1)
			fly(t)
		else:
			cam.rotate_y(dt*axis(KEY_LEFT,KEY_RIGHT))
			cam.rotate_object_local(Vector3.RIGHT,dt*axis(KEY_UP,KEY_DOWN))
			cam.translate_object_local(Vector3(axis(KEY_D,KEY_A),axis(KEY_E,KEY_Q),axis(KEY_S,KEY_W))*dt*14)
		return
	var now = Time.get_ticks_usec()
	if step>120:
		times.append(now-last)
		calls+=int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		triangles+=int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	last=now
	if step==720:
		times.sort()
		var total = times.reduce(func(a,b):return a+b,0)
		var metrics = {"load_ms":load_us/1000.0,"build_ms":build_us/1000.0,"fps":600000000.0/total,"p95_ms":times[569]/1000.0,"draws":calls/600.0,"primitives":triangles/600.0,"vram":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),"gpu":RenderingServer.get_video_adapter_name()}
		var out=FileAccess.open(folder+"/result.json",FileAccess.WRITE)
		out.store_string(JSON.stringify(metrics))
		out.close()
		get_tree().quit()
		return
	fly(maxf(0,(step-120)/600.0))
	step+=1
