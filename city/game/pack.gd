extends SceneTree

func _initialize():
	var p = PCKPacker.new()
	var err = p.pck_start("res://../work/Harbor.pck")
	for file in ["project.godot","main.tscn","main.gd"]:
		err |= p.add_file("res://"+file,"res://"+file)
	err |= p.flush()
	quit(err)
