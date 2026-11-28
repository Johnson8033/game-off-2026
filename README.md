# Game Off 2026

## Project structure

```text
.
├── addons/
│   └── dialogic/                  # Dialogic plugin
├── assets/
│   └── character art/            # Character artwork
├── dialogic/
│   ├── characters/               # Character definitions (.dch)
│   ├── styles/                   # Dialogic style resources
│   └── timelines/                # Dialogue scripts (.dtl)
│       ├── monday/
│       │   ├── day/
│       │   └── night/
│       └── placeholder.dtl       # Fallback for missing dialogue
├── scenes/
│   ├── main_menu.tscn
│   ├── game.tscn                 # Parent of the gameplay screens
│   ├── scheduling_screen.tscn
│   ├── shift_screen.tscn         # CCTV and dialogue
│   └── ending_screen.tscn
├── scripts/
│   ├── main_menu.gd              # Menu navigation
│   ├── game.gd                   # Game flow and dialogue queries
│   ├── game_state.gd             # Schedule, progression and shift history
│   ├── scheduling_screen.gd      # Employee selection and preview
│   ├── shift_screen.gd           # Timeline loading and outcome signals
│   ├── ending_screen.gd          # Ending results and restart
│   ├── employee.gd               # Employee enum and Dialogic IDs
│   └── employee_button.gd        # Employee ID assigned to each button
├── icon.svg                      # Project icon
├── project.godot                 # Godot project configuration
└── export_presets.cfg            # Web export settings
```

## How it works

- `Game` owns a `GameState` instance and switches between its child screens using `show()` and `hide()`.
- `SchedulingScreen` emits `schedule_confirmed` with the two selected employee IDs. `GameState` assigns the remaining employees to the night shift.
- `ShiftScreen` loads the appropriate Dialogic timeline and emits `shift_completed` with its outcome when it finishes.
- `Game` records each result before advancing from day to night, or returning to scheduling for the next day.
- After Wednesday night, `EndingScreen` displays the final results. Restart creates a fresh game state.

`GameState` stores the current day, current shift, employee assignments and a history of completed shifts (day, shift, employees and outcome). Outcomes are `GOOD`, `BAD` or `UNKNOWN`.

## Adding dialogue

Create `.dtl` files under `dialogic/timelines/<day>/<shift>/`.
Use lowercase employee IDs in alphabetical order for filenames, e.g. `tuesday/day/cordelle_roy.dtl`.

```text
join cordelle left
join roy right
cordelle: Shall we get started?
roy: Fine.
game: They finished their work. Good shift.
[signal arg="shift_good"]
```

Each playable path should execute exactly one outcome signal: `shift_good` or `shift_bad`. Missing timelines use `placeholder.dtl` and are recorded as `UNKNOWN`.

Hold Ctrl during dialogue to fast-forward for testing.

### Portrait positions

Five portrait positions are available:

- `leftmost`
- `left`
- `center`
- `right`
- `rightmost`

Example:

```text
join roy left
join cordelle right
join customer center
customer: Excuse me, can you help me?
leave customer
```

## Conditional dialogue

Dialogic timelines can query the history of completed shifts through `Game`.

### Available functions

| Function | Return type |
|---|---|
| `Game.has_worked_together(first, second, day, shift, outcome)` | Boolean |
| `Game.count_shifts_together(first, second, day, shift, outcome)` | Integer |
| `Game.count_employee_shifts(employee, outcome, day, shift)` | Integer |
| `Game.game_state.count_good_shifts()` | Integer |
| `Game.game_state.count_bad_shifts()` | Integer |

### Parameters

- Employee: `roy`, `cordelle`, `oleysa`, `durai`
- Day: `monday`, `tuesday`, `wednesday`
- Shift: `day`, `night`
- Outcome: `good`, `bad`, `unknown`

Day, shift and outcome are optional filters. Omit them or use an empty string (`""`) to ignore a filter.

### Examples

Check whether two employees have worked together before:

```text
if Game.has_worked_together("roy", "cordelle"):
	roy: Oh, you again.
else:
	roy: Hello.
```

Check whether they worked together on Monday night:

```text
if Game.has_worked_together("roy", "cordelle", "monday", "night"):
	cordelle: Remember what happened last night?
```

Check whether they have had a bad shift together:

```text
if Game.has_worked_together("roy", "cordelle", "", "", "bad"):
	roy: Hopefully things go better this time.
```

Count previous shifts together:

```text
if Game.count_shifts_together("roy", "cordelle") >= 2:
	cordelle: We're practically best friends now!
```

Check an individual employee's performance:

```text
if Game.count_employee_shifts("roy", "bad") >= 2:
	roy: These last few shifts have been awful.
```

Check overall store performance:

```text
if Game.game_state.count_good_shifts() >= 2:
	game: The store has been performing well lately.
```

Conditions only consider completed shifts, excluding the currently active shift. All history is reset when starting a new game.

## Web export

Use the existing Web export preset. Export all resources so dynamically loaded timelines are included. Keep generated builds out of Git; ZIP the exported files with `index.html` at the archive root for itch.io.

## TODO

- [x] Reduce game to three days
- [x] Support five portrait positions
- [x] Conditional dialogue
- [ ] Remaining timelines
- [ ] Final artwork
- [ ] UI styling
- [ ] Game title
- [ ] Credits

### Extra features

- [ ] Conditional endings
- [ ] Ending cutscenes
- [ ] Persistent saves