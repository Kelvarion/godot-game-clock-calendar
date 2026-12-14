# Game Clock & Calendar for Godot 4

A game clock with hours, days, four seasons and years, in typed GDScript. Signals fire once per hour, day, season and
year boundary, even when you jump ahead, and the whole clock saves as one number.

Tested on Godot 4.3, 4.7.2 and 4.8 (standard build, Windows). Web, mobile and C# projects have not been tested.

## Try it

Open `project.godot` and press F5. Space pauses, `1`-`3` change speed, `4` jumps to 06:00, `5` is next day.

## Add it to your game

Copy `addons/kelvarion_time/` into your project.

```gdscript
var clock := KlvGameClock.new()
clock.day_length_seconds = 120.0      # one game day = two real minutes
add_child(clock)
clock.set_time(0, 6.5)                # day 0, 06:30
clock.hour_changed.connect(func(hour: int): print(hour))
print(clock.date_text(), clock.clock_text())   # Spring 1, Year 1 06:30

clock.advance(30.0)                   # a signal fires for every boundary passed
var saved := clock.to_dict()          # one number of real state
clock.apply_dict(saved)
```

Limits: 2D-oriented game time only; no lighting, weather or scheduler in this sample; seasons only (no months).

## How it was made

Made with AI tools: the code is written by AI and checked by automated tests.

## License

[MIT](LICENSE).

## More

- Tutorial for the full kit: <https://kelvarionworks.com/assets/docs/day-night-weather/tutorial/>
- Documentation: <https://kelvarionworks.com/assets/docs/day-night-weather/>
- This sample on itch.io: <https://kelvarion.itch.io/godot-game-clock-calendar>
- The full Day-Night, Seasons & Weather Kit (separate paid kit with day and night lighting, seeded weather with
  code-drawn effects, night lamps and a calendar scheduler, not in this repository):
  <https://kelvarionworks.com/assets/?utm_source=github#godot-day-night-weather>
