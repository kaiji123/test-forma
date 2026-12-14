extends Node3D

const INK = Color("0b1023")
const MINT = Color("59f5da")
const SUN = Color("ffb45c")
const PINK = Color("ff547d")
const SOURCES = ["Blender", "Forma"]
const DATA = ["gate", "rotor"]
var world: Node3D
var camera: Camera3D
var ui := CanvasLayer.new()
var mode := 0
var source := 0
var model: Node3D
var parts: Array[Node3D] = []
var ship: Node3D
var lane := 1
var target := 0
var score := 0
var elapsed := 0.0
var playing := false
var finished := false
var summary := ""
var headline: Label
var stats: Label
var status: Label
var hint: Label
var profile := false
var frame := 0
var last_tick := 0
var samples: Array[int] = []
var calls := 0
var primitives := 0
var size_bytes := 0
var load_ms := 0.0
var results := []
var paints := {}
var smoke := false
var ticks := 0
var solo := false
var batch := false
var comparison := false
var pass_index := 0
const GAPS = [0,1,2,1,0,1,2,1]

func _ready():
	add_child(ui)
	comparison = "--compare" in OS.get_cmdline_user_args()
	batch = comparison or "--baseline" in OS.get_cmdline_user_args()
	if batch:
		solo = true
		profile = true
	smoke = "--smoke" in OS.get_cmdline_user_args()
	if "--forma" in OS.get_cmdline_user_args():
		source = 1
	setup()

func path(s):
	return "res://assets/%s_%s.glb" % [SOURCES[s].to_lower(), DATA[mode]]

func paint(tint: Color, flat = false):
	var key = [tint, flat]
	if not paints.has(key):
		var mat = StandardMaterial3D.new()
		mat.albedo_color = tint
		mat.roughness = 0.47
		if flat:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paints[key] = mat
	return paints[key]

func block(parent, pos, dimensions, tint, flat = false):
	var item = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = dimensions
	item.mesh = mesh
	item.material_override = paint(tint, flat)
	parent.add_child(item)
	item.position = pos
	return item

func label(x, y, font_size, tint, w = 1100):
	var l = Label.new()
	ui.add_child(l)
	l.position = Vector2(x,y)
	l.size.x = w
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", tint)
	l.add_theme_color_override("font_shadow_color", INK)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l

func setup():
	if world:
		world.free()
		for child in ui.get_children():
			child.free()
	parts.clear()
	world = Node3D.new()
	add_child(world)
	camera = Camera3D.new()
	world.add_child(camera)
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("27173f") if mode == 0 else INK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("c4d6ff")
	env.ambient_light_energy = 0.68
	camera.environment = env
	var light = DirectionalLight3D.new()
	world.add_child(light)
	light.rotation_degrees = Vector3(-56,-28,0)
	light.light_energy = 1.3
	score = 0
	elapsed = 0
	lane = 1
	target = 0
	playing = false
	finished = false
	frame = 0
	calls = 0
	primitives = 0
	samples.clear()
	var start = Time.get_ticks_usec()
	var doc = GLTFDocument.new()
	var state = GLTFState.new()
	var file = FileAccess.open(path(source), FileAccess.READ)
	if file and doc.append_from_buffer(file.get_buffer(file.get_length()), "", state) == OK:
		model = doc.generate_scene(state)
	if not is_instance_valid(model) or model.find_children("*","MeshInstance3D",true,false).is_empty():
		label(40,250,24,PINK).text = "Missing or invalid " + path(source) + "   /   Run play.cmd"
		profile = false
		return
	size_bytes = file.get_length()
	load_ms = (Time.get_ticks_usec()-start)/1000.0
	if mode == 0:
		build_road()
	else:
		build_board()
	model.free()
	for y in [0,568]:
		var bar = ColorRect.new()
		ui.add_child(bar)
		bar.color = INK
		bar.position.y = y
		bar.size = Vector2(1152,80)
	headline = label(30,12,29,Color.WHITE)
	label(32,49,14,MINT).text = "01    /    SUNSET SHIFT" if mode == 0 else "02    /    PULSE MILL"
	stats = label(435,16,17,Color("d6def8"),685)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var strip = ColorRect.new()
	ui.add_child(strip)
	strip.position = Vector2(0,533)
	strip.size = Vector2(1152,35)
	strip.color = Color("0b1023ce")
	status = label(0,536,20,Color.WHITE,1152)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint = label(32,578,17,SUN)
	label(32,610,15,Color("acbadd")).text = "1 / 2    Game          TAB    Swap exporter          B    Compare          P    Profile one          R    Restart          ESC    Quit"
	update_scene()
	refresh()

func instance_at(pos, tint):
	var obj = model.duplicate()
	world.add_child(obj)
	obj.position = pos
	parts.append(obj)
	recolor(obj,tint)
	return obj

func recolor(obj, tint):
	for m in obj.find_children("*","MeshInstance3D",true,false):
		m.material_override = paint(tint)

func build_road():
	camera.position = Vector3(0,4,8)
	camera.rotation.x = -0.275
	camera.fov = 56
	block(world, Vector3(0,-0.16,-30),Vector3(10,0.3,90),Color("322556"))
	for x in [-4.55,-1.5,1.5,4.55]:
		block(world, Vector3(x,0,-30), Vector3(.065,.04,90),PINK if abs(x)>4 else MINT,true)
	for i in 30:
		block(world,Vector3(0,0,-i*2.5+5),Vector3(9,.01,.035),Color("695393"),true)
	for i in 48:
		var h = 2 + (i*17 % 11)*.65
		var x = (7+i%4)*(-1 if i%2 else 1)
		block(world, Vector3(x,h/2-2,-i*1.55),Vector3(2,h,2),Color("171633"),true)
		block(world, Vector3(x,h-2,-i*1.55),Vector3(2,.05,2),Color("9f4dad"),true)
	for i in 22:
		var y = i*.72-7.5
		block(world, Vector3(0,6+y,-83),Vector3(2*sqrt(64-y*y),.41+i*.014,.1),PINK.lerp(SUN,i/21.0),true)
	ship = Node3D.new()
	world.add_child(ship)
	block(ship,Vector3.ZERO,Vector3(1.15,.42,1.75),MINT)
	block(ship,Vector3(0,.29,.1),Vector3(.8,.32,.85),INK)
	for x in [-.68,.68]:
		block(ship,Vector3(x,0,.25),Vector3(.27,.36,1.6),Color.WHITE)
		block(ship,Vector3(x,0,1.06),Vector3(.22,.23,.08),PINK,true)
	for i in 16:
		instance_at(Vector3.ZERO,SUN).rotation.x = PI/2

func build_board():
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 12.25
	camera.position = Vector3(0,15,5)
	camera.look_at(Vector3.ZERO)
	for i in 32:
		var pos = Vector3((i%8-3.5)*2.25,0,(floori(i/8.0)-1.5)*2.18-.4)
		block(world,pos-Vector3.UP*.33,Vector3(2.16,.25,2.09),Color("15304a"))
		block(world,pos-Vector3.UP*.19,Vector3(1.9,.015,.045),MINT,true)
		instance_at(pos,MINT if i==0 else Color("527399"))

func update_scene():
	if mode == 0:
		ship.position = Vector3((lane-1)*3,.45,2)
		for i in parts.size():
			var row = i >> 1
			var z = fposmod(elapsed*10.0-row*8.0-13.0,64.0)-59.0
			var gap = GAPS[row]
			var x = ((gap+1+i%2)%3-1)*3
			parts[i].position = Vector3(x,.75,z)
			parts[i].visible = elapsed >= row*.8-5.0
	else:
		for i in parts.size():
			parts[i].rotation.y = elapsed*(1+i%5*.27)*(-1 if i%2 else 1)

func refresh():
	if profile:
		headline.text = "BENCHMARK"
		stats.text = "Fixed replay    /    120 warm-up frames    /    600 samples"
		status.text = "Pass %d     /     %03d of 600" % [1 if solo else source+1,maxi(0,frame-120)]
		return
	headline.text = SOURCES[source].to_upper() + "   /   %02d" % score
	stats.text = "%d FPS     %d draws     %d primitives     %d copies\n%.1f KiB     %.2f ms GLB load" % [Engine.get_frames_per_second(),draw_count(),primitive_count(),parts.size(),size_bytes/1024.0,load_ms]
	hint.text = "Left / Right    Change lane     •     Pass 20 gates" if mode == 0 else "Click the mint rotor     •     Score 15 hits in 20 seconds"
	status.text = "SPACE    /    Start" if not playing else ""
	if playing and mode == 1:
		status.text = "%.1f s" % maxf(0,20-elapsed)
	if finished:
		status.text = ("CLEAR" if score >= [20,15][mode] else "ROUND OVER") + "    /    R to retry"
	if summary:
		status.text = summary

func draw_count():
	return int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))

func primitive_count():
	return int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func _unhandled_input(event):
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
	if profile:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		summary = ""
		match event.keycode:
			KEY_1, KEY_2, KEY_TAB, KEY_R:
				if event.keycode == KEY_TAB:
					if not FileAccess.file_exists(path(1-source)):
						summary = "Run play.cmd to build " + SOURCES[1-source] + " assets"
						return
					source = 1-source
				elif event.keycode != KEY_R:
					mode = event.keycode-KEY_1
					if not FileAccess.file_exists(path(source)):
						source = 0
				setup()
			KEY_B, KEY_P:
				solo = event.keycode == KEY_P
				if not solo and not FileAccess.file_exists(path(1)):
					summary = "Forma export missing    /    Run play.cmd"
					return
				results.clear()
				if not solo:
					source = 0
				profile = true
				setup()
			KEY_SPACE:
				playing = not finished
			KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D:
				if playing:
					lane = clampi(lane+(-1 if event.keycode in [KEY_LEFT,KEY_A] else 1),0,2)
	if mode == 1 and playing and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var center = camera.unproject_position(parts[target].position)
		if center.distance_to(event.position)<52:
			score += 1
			next_target()
			if score == 15:
				end_round()

func next_target():
	recolor(parts[target],Color("527399"))
	target = (target*5+13)%32
	recolor(parts[target],MINT)

func end_round():
	finished = true
	playing = false

func _process(dt):
	if parts.is_empty():
		return
	ticks += 1
	if smoke:
		test_step()
	if profile:
		measure()
	elif playing:
		var prior = elapsed
		elapsed += dt
		if mode == 0:
			while elapsed >= 1.0+score*.8:
				if lane != GAPS[score%8]:
					end_round()
					break
				score += 1
				if score == 20:
					end_round()
					break
		elif elapsed >= 20:
			end_round()
		elif int(prior) != int(elapsed):
			next_target()
	update_scene()
	if (frame if profile else ticks)%12 == 0:
		refresh()

func measure():
	var now = Time.get_ticks_usec()
	if frame > 120:
		samples.append(now-last_tick)
		calls += draw_count()
		primitives += primitive_count()
	last_tick = now
	if frame == 720:
		samples.sort()
		var total = samples.reduce(func(a,b): return a+b,0)
		var mean = total/600000.0
		var p95 = samples[569]/1000.0
		results.append("%s %.2f ms (p95 %.2f)" % [SOURCES[source],mean,p95])
		var csv = "res://comparison.csv" if comparison else "res://foundry.csv"
		var out = FileAccess.open(csv,FileAccess.READ_WRITE if FileAccess.file_exists(csv) else FileAccess.WRITE)
		if out:
			out.seek_end()
			if out.get_position()==0:
				out.store_csv_line(["time","model","source","bytes","copies","load_ms","mean_ms","p95_ms","avg_draws","avg_primitives"])
			out.store_csv_line([Time.get_datetime_string_from_system(),DATA[mode],SOURCES[source],str(size_bytes),str(parts.size()),str(load_ms),str(mean),str(p95),str(calls/600.0),str(primitives/600.0)])
			out.close()
			print(ProjectSettings.globalize_path(csv), "  ", results.back())
		else:
			push_error("CSV unavailable")
		if comparison:
			pass_index += 1
			if pass_index == 24:
				get_tree().quit()
				return
			mode = (pass_index >> 1) % 2
			source = (pass_index % 2) ^ ((pass_index >> 2) % 2)
		elif batch and mode == 0:
			mode = 1
		elif batch:
			profile = false
			get_tree().quit()
			return
		elif not solo and source == 0:
			source = 1
		else:
			profile = false
			summary = "     /     ".join(results)
		setup()
		return
	elapsed = frame/60.0
	lane = GAPS[maxi(0,floori((elapsed-.6)/.8))%8]
	frame += 1

func test_step():
	if ticks in [8,18] and DisplayServer.get_name() != "headless":
		get_viewport().get_texture().get_image().save_png("res://%s.png" % DATA[mode])
	if ticks == 9:
		for i in 20:
			elapsed = 1.001 + .8*i
			update_scene()
			var barrier = parts[2*(i%8)]
			assert(abs(barrier.position.z-2)<.02 and barrier.visible)
			assert(barrier.position.x != (GAPS[i%8]-1)*3)
	if ticks == 10:
		playing = true
		elapsed = 1.01
	elif ticks == 11:
		assert(finished)
		mode = 1
		setup()
	elif ticks == 19:
		playing = true
		for i in 15:
			var hit = InputEventMouseButton.new()
			hit.pressed = true
			hit.button_index = MOUSE_BUTTON_LEFT
			hit.position = camera.unproject_position(parts[target].position)
			_unhandled_input(hit)
		assert(finished and score == 15)
		print("Smoke passed")
		get_tree().quit()
