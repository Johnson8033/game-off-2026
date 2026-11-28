class_name GameState
extends RefCounted

enum Day {
	MONDAY,
	TUESDAY,
	WEDNESDAY
}

enum Shift {
	DAY,
	NIGHT
}

enum ShiftOutcome {
	UNKNOWN,
	GOOD,
	BAD
}

var current_day: Day = Day.MONDAY
var current_shift: Shift = Shift.DAY

var day_employees: Array[Employee.Id] = []
var night_employees: Array[Employee.Id] = []
var shift_history: Array[Dictionary] = []


func set_schedule(employees: Array[Employee.Id]) -> void:
	day_employees = employees.duplicate()

	night_employees = [
		Employee.Id.ROY,
		Employee.Id.CORDELLE,
		Employee.Id.OLEYSA,
		Employee.Id.DURAI
	]

	for employee in day_employees:
		night_employees.erase(employee)


func get_current_employees() -> Array[Employee.Id]:
	if current_shift == Shift.DAY:
		return day_employees

	return night_employees


func record_shift(outcome: ShiftOutcome) -> void:
	shift_history.append({
		"day": current_day,
		"shift": current_shift,
		"employees": get_current_employees().duplicate(),
		"outcome": outcome
	})


func count_good_shifts() -> int:
	return shift_history.filter(
		func(result): return result["outcome"] == ShiftOutcome.GOOD
	).size()


func count_bad_shifts() -> int:
	return shift_history.filter(
		func(result): return result["outcome"] == ShiftOutcome.BAD
	).size()


func advance_day() -> bool:
	if current_day == Day.WEDNESDAY:
		return false

	current_day = (current_day + 1) as Day
	current_shift = Shift.DAY

	day_employees.clear()
	night_employees.clear()

	return true


func count_matching_shifts(
	employees: Array[Employee.Id],
	day: int = -1,
	shift: int = -1,
	outcome: int = -1
) -> int:
	var count := 0

	for result in shift_history:
		if day != -1 and result["day"] != day:
			continue

		if shift != -1 and result["shift"] != shift:
			continue

		if outcome != -1 and result["outcome"] != outcome:
			continue

		var matches := true

		for employee in employees:
			if employee not in result["employees"]:
				matches = false
				break

		if matches:
			count += 1

	return count
