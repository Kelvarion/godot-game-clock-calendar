extends Control
## Free Lite demo: the game clock and calendar, shown as text.
##
##   Space pause   1 normal   2 fast   3 faster   4 jump to 06:00   5 next day

var clock: KlvGameClock
var _label: Label
var _log: Array[String] = []


func _ready() -> void:
	var back := ColorRect.new()
	back.color = Color("#070a14")
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	clock = KlvGameClock.new()
	clock.day_length_seconds = 60.0
	add_child(clock)
	clock.set_time(0, 7.0)
	_label = Label.new()
	_label.position = Vector2(32, 24)
	_label.add_theme_font_size_override("font_size", 20)
	add_child(_label)
	clock.hour_changed.connect(func(hour: int) -> void: _note("%02d:00" % hour))
	clock.day_changed.connect(func(day: int) -> void: _note("New day: %d" % (day + 1)))
	clock.season_changed.connect(func(season: int) -> void: _note("New season: %s" % KlvGameClock.SEASON_NAMES[season]))
	_show()


func _process(_delta: float) -> void:
	_show()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_SPACE: clock.time_scale = 0.0 if clock.time_scale > 0.0 else 1.0
		KEY_1: clock.time_scale = 1.0
		KEY_2: clock.time_scale = 20.0
		KEY_3: clock.time_scale = 200.0
		KEY_4: clock.advance_to_hour(6.0)
		KEY_5: clock.advance(24.0)


func _note(text: String) -> void:
	_log.append(text)
	while _log.size() > 9:
		_log.pop_front()


func _show() -> void:
	var lines: Array[String] = [
		"KLV GAME CLOCK (Lite)",
		"",
		"%s     %s     %s" % [clock.clock_text(), clock.date_text(), KlvGameClock.WEEKDAY_NAMES[clock.weekday()]],
		"%s    speed x%s" % [clock.period(), str(clock.time_scale)],
		"",
		"Signals:",
	]
	lines.append_array(_log)
	lines.append("")
	lines.append("Keys: Space pause  1-3 speed  4 jump to 06:00  5 next day")
	_label.text = "\n".join(lines)
