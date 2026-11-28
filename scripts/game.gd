
extends Control

@export var scheduling_screen: SchedulingScreen
@export var shift_screen: ShiftScreen
@export var ending_screen: EndingScreen

var game_state := GameState.new()


func _ready() -> void:
	shift_screen.hide()
	ending_screen.hide()
	
	scheduling_screen.set_day(game_state.current_day)

	scheduling_screen.schedule_confirmed.connect(
		_on_schedule_confirmed
	)

	shift_screen.shift_completed.connect(
		_on_shift_completed, CONNECT_DEFERRED
	)


func _on_schedule_confirmed(
	day_employees: Array[Employee.Id]
) -> void:
	game_state.set_schedule(day_employees)

	if not _prepare_current_shift():
		scheduling_screen.selection_label.text = (
            "No conversation available for this pairing."
		)
		return

	scheduling_screen.hide()
	shift_screen.show()


func _prepare_current_shift() -> bool:
	shift_screen.update_performance(
		game_state.count_good_shifts(),
		game_state.count_bad_shifts()
	)

	return shift_screen.configure(
		game_state.get_current_employees(),
		game_state.current_day,
		game_state.current_shift
	)


func _on_shift_completed(
	outcome: GameState.ShiftOutcome
) -> void:
	game_state.record_shift(outcome)

	print("Good shifts: ", game_state.count_good_shifts())
	print("Bad shifts: ", game_state.count_bad_shifts())

	if game_state.current_shift == GameState.Shift.DAY:
		game_state.current_shift = GameState.Shift.NIGHT

		if not _prepare_current_shift():
			shift_screen.status_label.text = "Night timeline missing."

	elif game_state.advance_day():
		shift_screen.hide()
		scheduling_screen.set_day(game_state.current_day)
		scheduling_screen.reset_selection()
		scheduling_screen.show()

	else:
		_finish_game()


func _count_history(
	employees: Array[String],
	day: String = "",
	shift: String = "",
	outcome: String = ""
) -> int:
	var employee_ids: Array[Employee.Id] = []

	for employee in employees:
		var id: Variant = Employee.DIALOGIC_IDS.find_key(
			employee.to_lower()
		)

		if id == null:
			push_warning("Invalid employee ID: " + employee)
			return 0

		if id in employee_ids:
			push_warning("Duplicate employee in history query.")
			return 0

		employee_ids.append(id as Employee.Id)

	var day_id: int = GameState.Day.get(day.to_upper(), -1)
	var shift_id: int = GameState.Shift.get(shift.to_upper(), -1)
	var outcome_id: int = GameState.ShiftOutcome.get(
		outcome.to_upper(), -1
	)

	if (
		(day != "" and day_id == -1)
		or (shift != "" and shift_id == -1)
		or (outcome != "" and outcome_id == -1)
	):
		push_warning("Invalid shift history filter.")
		return 0

	return game_state.count_matching_shifts(
		employee_ids,
		day_id,
		shift_id,
		outcome_id
	)


func count_shifts_together(
	first: String,
	second: String,
	day: String = "",
	shift: String = "",
	outcome: String = ""
) -> int:
	return _count_history(
		[first, second],
		day,
		shift,
		outcome
	)


func has_worked_together(
	first: String,
	second: String,
	day: String = "",
	shift: String = "",
	outcome: String = ""
) -> bool:
	return count_shifts_together(
		first,
		second,
		day,
		shift,
		outcome
	) > 0


func count_employee_shifts(
	employee: String,
	outcome: String = "",
	day: String = "",
	shift: String = ""
) -> int:
	return _count_history(
		[employee],
		day,
		shift,
		outcome
	)


func _finish_game() -> void:
	shift_screen.hide()
	ending_screen.configure(game_state)
	ending_screen.show()
