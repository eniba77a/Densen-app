extends Node
## Smoke check: runs the demo scene and confirms it rendered the projected JSON.
## Run: godot --headless --path godot/densen-app res://scenes/check.tscn
## Exit code 0 = pass, 1 = fail.

func _ready() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	if packed == null:
		_fail("could not load res://scenes/main.tscn")
		return

	var main: Node = packed.instantiate()
	add_child(main)
	await get_tree().process_frame
	await get_tree().process_frame

	var projection: Node = get_node("/root/DensenProjection")
	var courses: Array = projection.courses
	if courses.is_empty():
		_fail("projection courses are empty (data JSON not loaded)")
		return

	# The demo scene shows one heading label, then one label per course.
	var labels: Array = _find_labels(main)
	var rows := labels.size() - 1
	if rows != courses.size():
		_fail("expected %d course rows, found %d" % [courses.size(), rows])
		return

	var first_title := str(courses[0].get("title", ""))
	if not str(labels[1].text).begins_with(first_title):
		_fail("first course row does not show '%s'" % first_title)
		return

	print("GODOT CHECK: PASS — demo scene loaded %d courses from JSON" % courses.size())
	get_tree().quit(0)


func _fail(message: String) -> void:
	printerr("GODOT CHECK: FAIL — %s" % message)
	get_tree().quit(1)


func _find_labels(node: Node) -> Array:
	var found: Array = []
	if node is Label:
		found.append(node)
	for child in node.get_children():
		found.append_array(_find_labels(child))
	return found
