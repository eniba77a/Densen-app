extends Control
## Small demo scene: lists the projected courses from the Densen app.
## Replace or extend it with real Godot screens; the data layer is the autoload.

func _ready() -> void:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(box)

	var heading := Label.new()
	heading.text = "%s · %d" % [DensenProjection.t("nav.learn", "en"), DensenProjection.courses.size()]
	box.add_child(heading)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)

	for course in DensenProjection.courses:
		var label := Label.new()
		label.text = "%s — %s · %s · %d min" % [
			str(course.get("title", "")),
			str(course.get("level", "")),
			str(course.get("style", "")),
			DensenProjection.course_minutes(course),
		]
		list.add_child(label)
