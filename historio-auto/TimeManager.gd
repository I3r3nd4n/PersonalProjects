# TimeManager.gd (Autoload)
extends Node

signal day_ticked(day: int, month: int, year: int, date_str: String)
signal month_ticked(month: int, year: int, date_str: String)
signal speed_changed(new_speed: int)

var day: int = 1
var month: int = 1
var year: int = 1957

var current_speed: int = 1
var _accumulator: float = 0.0

const SECONDS_PER_DAY := {
	1: 0.45,
	2: 0.18,
	3: 0.05
}

const MONTH_NAMES: Array[String] = [
	"", "JAN", "FEB", "MAR", "APR", "MAY", "JUN",
	"JUL", "AUG", "SEP", "OCT", "NOV", "DEC"
]

func _ready() -> void:
	# Keeps TimeManager running even if get_tree().paused was triggered elsewhere
	process_mode = Node.PROCESS_MODE_ALWAYS
	current_speed = 1
	call_deferred("_emit_initial_date")

func _emit_initial_date() -> void:
	emit_signal("day_ticked", day, month, year, get_formatted_date())

func _process(delta: float) -> void:
	if current_speed <= 0:
		return

	_accumulator += delta
	var step: float = SECONDS_PER_DAY.get(current_speed, 0.45)

	while _accumulator >= step:
		_accumulator -= step
		_advance_one_day()

func set_speed(speed_level: int) -> void:
	current_speed = clamp(speed_level, 0, 3)
	_accumulator = 0.0
	emit_signal("speed_changed", current_speed)

func _advance_one_day() -> void:
	day += 1
	var max_days: int = _get_days_in_month(month, year)

	if day > max_days:
		day = 1
		month += 1
		if month > 12:
			month = 1
			year += 1

		var full_date := get_formatted_date()
		emit_signal("month_ticked", month, year, full_date)
		emit_signal("day_ticked", day, month, year, full_date)
	else:
		emit_signal("day_ticked", day, month, year, get_formatted_date())

func _get_days_in_month(m: int, y: int) -> int:
	match m:
		1, 3, 5, 7, 8, 10, 12: return 31
		4, 6, 9, 11: return 30
		2:
			var is_leap := (y % 4 == 0 and y % 100 != 0) or (y % 400 == 0)
			return 29 if is_leap else 28
	return 30

func get_formatted_date() -> String:
	return "%s %02d, %d" % [MONTH_NAMES[month], day, year]
