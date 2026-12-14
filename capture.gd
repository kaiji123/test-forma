extends SceneTree

func _initialize():
	capture.call_deferred()

func capture():
	var game = load("res://main.gd").new()
	root.add_child(game)
	game.set_process(false)
	for export_id in 2:
		game.source = export_id
		for game_id in 2:
			game.mode = game_id
			game.setup()
			if game.parts.is_empty():
				quit(1)
				return
			game.headline.text = game.SOURCES[export_id].to_upper()
			game.stats.text = "%s   /   %.1f KiB" % [game.DATA[game_id].to_upper(), game.size_bytes/1024.0]
			game.stats.add_theme_font_size_override("font_size",26)
			game.ui.get_child(-1).hide()
			game.ui.get_child(-4).hide()
			game.status.hide()
			game.hint.add_theme_font_size_override("font_size",24)
			game.hint.text = "Game view    /    %d instances" % game.parts.size()
			for i in 180:
				if i < 90:
					game.elapsed = i/30.0
					game.lane = game.GAPS[maxi(0,floori((game.elapsed-.6)/.8))%8]
					if game_id and i in [24,48,72]:
						game.next_target()
					game.update_scene()
				else:
					if i == 90:
						for child in game.world.get_children():
							if child is Node3D and child != game.parts[0] and child != game.camera and not child is Light3D:
								child.hide()
						game.parts[0].position = Vector3.ZERO
						game.parts[0].rotation = Vector3(PI/2,0,0)
						game.recolor(game.parts[0],game.SUN if game_id == 0 else game.MINT)
						game.camera.projection = Camera3D.PROJECTION_ORTHOGONAL
						game.camera.size = 3.25
						game.hint.text = "Model detail    /    Shared material and lighting"
					var a = (i-90)/89.0 * PI * 1.4 - 0.48
					game.camera.position = Vector3(5*sin(a),1.65,5*cos(a))
					game.camera.look_at(Vector3.ZERO)
				await RenderingServer.frame_post_draw
				var img = root.get_texture().get_image()
				if img.save_png("res://cache/%d_%03d.png" % [export_id,game_id*180+i]) != OK:
					quit(1)
					return
	quit()
