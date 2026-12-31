extends SceneTree

func _init():
	var f := FileAccess.open("res://dist/Godot-LICENSE.txt",FileAccess.WRITE)
	f.store_line(Engine.get_license_text())
	for item in Engine.get_copyright_info():
		f.store_line("\n"+item.name)
		for part in item.parts:
			for line in part.copyright: f.store_line("Copyright "+line)
			f.store_line("License: "+part.license)
	for id in Engine.get_license_info():
		f.store_line("\n"+id+"\n"+Engine.get_license_info()[id])
	f.close()
	quit()
