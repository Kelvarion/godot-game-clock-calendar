# AGENTS.md: Kelvarion Game Clock & Calendar (free Lite of the Day-Night, Seasons & Weather Kit) for Godot 4

For coding assistants. The API below is taken from the kit's own source files in `addons/kelvarion_time/`. If this file and the source disagree, the source is right.

Tested on: Godot 4.3, 4.7.2 and 4.8 (standard build, Windows). Not tested: .NET, web, mobile, Godot 3.
Plain typed GDScript: no plugin to enable, no autoloads, no dependencies. Every class name starts with `Klv`. Copy the `addons/kelvarion_time/` folder into your project.
The walkthrough with runnable examples is `README.txt` in this folder: read the section for the class you are using before you write code.

## Rules that cause most mistakes
- Time is one number, `total_hours`, so a save is a single value. Use `set_time(day, hour)`, `advance(hours)` (never goes backwards) and the readers `day()`, `hour()`, `season()`, `year()`, `clock_text()`, `date_text()`.
- Signals fire once per boundary crossed, so `advance(72.0)` announces every hour and day in order. `time_scale` speeds time up or stops it; `auto_tick = false` lets you call `tick(delta)` yourself.
- The Lite has only `KlvGameClock`. Lighting, weather, lamps and the scheduler are in the full kit: do not write code that uses `KlvDayNightCycle`, `KlvWeatherSystem`, `KlvNightLight` or `KlvSchedule` in a project that has the Lite alone.

## Godot 3 idioms: do not use them
This is Godot 4 GDScript 2.0. Write the Godot 4 form:
- `@export var x: float = 1.0`, not `export var x = 1.0`; `@onready var n = $Child`, not `onready var`.
- `signal.connect(callable)` and `signal.emit(args)`, not `connect("signal", self, "method")` or `emit_signal(...)`.
- `await get_tree().process_frame`, not `yield(...)`. `PackedScene.instantiate()`, not `instance()`.
- `StringName` literals such as `&"coin"`. `Callable`, not `FuncRef`. `FileAccess.open(...)`, not `File.new()`.
- `class_name` classes are global: use `KlvSomething.new()` directly instead of `preload`-ing the script. If the editor reports an unknown `Klv` class, let it finish importing or reopen the project once.

## Run it
The Lite has no test suite. Open `project.godot` and press F5 for the demo, or run headless: `godot --headless --path . --import` once, then your own scene.

## API (from the source)

### KlvGameClock  (extends Node, `kelvarion_time/core/game_clock.gd`)
A game clock with a calendar: hours, days, four seasons and years. Time is one number, total_hours, so a save is a single value and the same input always gives the same date. The clock ticks itself in _process; set auto_tick to false and call tick(delta) yourself (for example in a paused game or a unit test).
```gdscript
var clock := KlvGameClock.new()
clock.day_length_seconds = 120.0        # one game day takes two real minutes
add_child(clock)
clock.hour_changed.connect(func(hour): print("It is now ", hour, ":00"))
clock.set_time(0, 6.5)                  # day 0, 06:30
clock.advance(30.0)                     # jump 30 hours, signals fire for each hour passed
```

Signals:
```gdscript
## Emitted once for every hour boundary crossed, after any day, season or year signal.
signal hour_changed(hour: int)
## Emitted at every midnight with the new absolute day number (0 is the first day).
signal day_changed(day: int)
signal season_changed(season: int)
signal year_changed(year: int)
## Emitted when set_time() or apply_dict() jumps the clock, so listeners can resync.
signal time_jumped
```
Enums:
```gdscript
enum Season { SPRING, SUMMER, AUTUMN, WINTER }
```
Constants:
```gdscript
const HOURS_PER_DAY := 24
const SEASON_NAMES := ["Spring", "Summer", "Autumn", "Winter"]
const WEEKDAY_NAMES := ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
```
Exported properties:
```gdscript
## Real seconds for one whole game day at time_scale 1.
@export_range(1.0, 86400.0, 1.0, "or_greater") var day_length_seconds := 120.0
@export_range(1, 90) var days_per_season := 7:
## Multiplies the speed. 0 stops time; 60 makes a day pass 60 times faster.
@export_range(0.0, 10000.0, 0.1, "or_greater") var time_scale := 1.0
@export var auto_tick := true
```
Public variables:
```gdscript
## Hours since day 0, 00:00. The only state the clock keeps.
var total_hours := 0.0
## While hour_changed or day_changed is being emitted: the absolute hour count (since day 0) of the boundary being announced. A long advance() emits many signals after total_hours has already moved on, so use this, not hour() or day(), to know which boundary it is.
var boundary_hours := 0
```
Methods (`_init` is the constructor):
```gdscript
## Moves time forward by real seconds, scaled by time_scale.
func tick(delta: float) -> void
## Moves time forward by game hours (never backwards) and emits a signal for every hour, day, season and year boundary crossed.
func advance(hours: float) -> void
## Jumps to a day (0 is the first) and an hour (06.5 means 06:30). Fires time_jumped only.
func set_time(p_day: int, p_hour: float) -> void
## Moves forward to the next time the clock shows this hour (today if it is still ahead).
func advance_to_hour(p_hour: float) -> void
func day() -> int
## 0.0 up to 24.0, so 13.5 is 13:30.
func hour_float() -> float
func hour() -> int
func minute() -> int
func season() -> int
func season_name() -> String
## 1-based, so the first day of every season is 1.
func day_of_season() -> int
func year() -> int
func weekday() -> int
func season_of_day(p_day: int) -> int
func year_of_day(p_day: int) -> int
## "06:30"
func clock_text() -> String
## "Spring 1, Year 1" (years are shown from 1).
func date_text() -> String
## One of "dawn", "day", "dusk" or "night", from the fixed hours 5, 8, 17 and 20.
func period() -> String
## Absolute day number of the next first day of a season (a wrap into next year if needed).
func next_season_start_day(p_season: int) -> int
func to_dict() -> Dictionary
## Loads a saved dictionary. Missing or odd values keep the current setting.
func apply_dict(data: Dictionary) -> void
```

License: see LICENSE.txt in this folder.
