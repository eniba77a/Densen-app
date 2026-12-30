extends Node
## Saves a PNG of the demo scene (the course list).
## Run: godot --path godot/densen-app res://scenes/screenshot.tscn -- /abs/out.png
## The output path is the first user argument after "--".

func _ready() -> void:
	var out_path := "res://course_list.png"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out_path = args[0]

	var packed: PackedScene = load("res://scenes/main.tscn")
	if packed == null:
		printerr("SCREENSHOT: FAIL — could not load res://scenes/main.tscn")
		get_tree().quit(1)
		return

	add_child(packed.instantiate())
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw

	var image: Image = get_viewport().get_texture().get_image()
	var err := image.save_png(out_path)
	if err != OK:
		printerr("SCREENSHOT: FAIL — %s" % error_string(err))
		get_tree().quit(1)
		return
	print("SCREENSHOT: saved %dx%d to %s" % [image.get_width(), image.get_height(), out_path])
	get_tree().quit(0)
