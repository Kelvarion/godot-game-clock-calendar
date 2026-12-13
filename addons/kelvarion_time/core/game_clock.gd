## A game clock with a calendar: hours, days, four seasons and years.
##
##     var clock := KlvGameClock.new()
##     clock.day_length_seconds = 120.0        # one game day takes two real minutes
##     add_child(clock)
##     clock.hour_changed.connect(func(hour): print("It is now ", hour, ":00"))
##     clock.set_time(0, 6.5)                  # day 0, 06:30
##     clock.advance(30.0)                     # jump 30 hours, signals fire for each hour passed
##
## Time is one number, total_hours, so a save is a single value and the same
## input always gives the same date. The clock ticks itself in _process; set
## auto_tick to false and call tick(delta) yourself (for example in a paused
## game or a unit test).
class_name KlvGameClock
extends Node

## Emitted once for every hour boundary crossed, after any day, season or year signal.
signal hour_changed(hour: int)
## Emitted at every midnight with the new absolute day number (0 is the first day).
signal day_changed(day: int)
signal season_changed(season: int)
signal year_changed(year: int)
## Emitted when set_time() or apply_dict() jumps the clock, so listeners can resync.
signal time_jumped

enum Season { SPRING, SUMMER, AUTUMN, WINTER }

const HOURS_PER_DAY := 24
const SEASON_NAMES := ["Spring", "Summer", "Autumn", "Winter"]
const WEEKDAY_NAMES := ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

## Real seconds for one whole game day at time_scale 1.
@export_range(1.0, 86400.0, 1.0, "or_greater") var day_length_seconds := 120.0
@export_range(1, 90) var days_per_season := 7:
	set(value):
		days_per_season = maxi(1, value)
## Multiplies the speed. 0 stops time; 60 makes a day pass 60 times faster.
@export_range(0.0, 10000.0, 0.1, "or_greater") var time_scale := 1.0
@export var auto_tick := true

## Hours since day 0, 00:00. The only state the clock keeps.
var total_hours := 0.0
## While hour_changed or day_changed is being emitted: the absolute hour count (since day 0)
## of the boundary being announced. A long advance() emits many signals after total_hours
## has already moved on, so use this, not hour() or day(), to know which boundary it is.
var boundary_hours := 0


func _ready() -> void:
	set_process(auto_tick)


func _process(delta: float) -> void:
	tick(delta)


## Moves time forward by real seconds, scaled by time_scale.
func tick(delta: float) -> void:
	if time_scale > 0.0 and delta > 0.0:
		advance(delta * time_scale * float(HOURS_PER_DAY) / maxf(day_length_seconds, 0.001))


## Moves time forward by game hours (never backwards) and emits a signal for every
## hour, day, season and year boundary crossed.
func advance(hours: float) -> void:
	if hours <= 0.0:
		return
	var before := floori(total_hours)
	total_hours += hours
	for boundary in range(before + 1, floori(total_hours) + 1):
		boundary_hours = boundary
		if boundary % HOURS_PER_DAY == 0:
			var new_day := floori(float(boundary) / float(HOURS_PER_DAY))
			day_changed.emit(new_day)
			if new_day % days_per_season == 0:
				season_changed.emit(season_of_day(new_day))
				if new_day % (days_per_season * 4) == 0:
					year_changed.emit(year_of_day(new_day))
		hour_changed.emit(boundary % HOURS_PER_DAY)


## Jumps to a day (0 is the first) and an hour (06.5 means 06:30). Fires time_jumped only.
func set_time(p_day: int, p_hour: float) -> void:
	total_hours = float(maxi(p_day, 0)) * HOURS_PER_DAY + clampf(p_hour, 0.0, 23.999)
	time_jumped.emit()


## Moves forward to the next time the clock shows this hour (today if it is still ahead).
func advance_to_hour(p_hour: float) -> void:
	var target := clampf(p_hour, 0.0, 23.999)
	var now := hour_float()
	advance(target - now if target > now else target - now + float(HOURS_PER_DAY))


func day() -> int:
	return floori(total_hours / float(HOURS_PER_DAY))


## 0.0 up to 24.0, so 13.5 is 13:30.
func hour_float() -> float:
	return fmod(total_hours, float(HOURS_PER_DAY))


func hour() -> int:
	return floori(hour_float())


func minute() -> int:
	return floori((hour_float() - float(hour())) * 60.0)


func season() -> int:
	return season_of_day(day())


func season_name() -> String:
	return SEASON_NAMES[season()]


## 1-based, so the first day of every season is 1.
func day_of_season() -> int:
	return day() % days_per_season + 1


func year() -> int:
	return year_of_day(day())


func weekday() -> int:
	return day() % 7


func season_of_day(p_day: int) -> int:
	return floori(float(p_day) / float(days_per_season)) % 4


func year_of_day(p_day: int) -> int:
	return floori(float(p_day) / float(days_per_season * 4))


## "06:30"
func clock_text() -> String:
	return "%02d:%02d" % [hour(), minute()]


## "Spring 1, Year 1" (years are shown from 1).
func date_text() -> String:
	return "%s %d, Year %d" % [season_name(), day_of_season(), year() + 1]


## One of "dawn", "day", "dusk" or "night", from the fixed hours 5, 8, 17 and 20.
func period() -> String:
	var h := hour_float()
	if h >= 5.0 and h < 8.0:
		return "dawn"
	if h >= 8.0 and h < 17.0:
		return "day"
	if h >= 17.0 and h < 20.0:
		return "dusk"
	return "night"


## Absolute day number of the next first day of a season (a wrap into next year if needed).
func next_season_start_day(p_season: int) -> int:
	var current := day()
	var start := (current - current % (days_per_season * 4)) + (p_season % 4) * days_per_season
	return start if start > current else start + days_per_season * 4


func to_dict() -> Dictionary:
	return {"version": 1, "total_hours": total_hours, "day_length_seconds": day_length_seconds, "days_per_season": days_per_season, "time_scale": time_scale}


## Loads a saved dictionary. Missing or odd values keep the current setting.
func apply_dict(data: Dictionary) -> void:
	days_per_season = int(data.get("days_per_season", days_per_season))
	day_length_seconds = maxf(float(data.get("day_length_seconds", day_length_seconds)), 1.0)
	time_scale = maxf(float(data.get("time_scale", time_scale)), 0.0)
	total_hours = maxf(float(data.get("total_hours", total_hours)), 0.0)
	time_jumped.emit()
