# RivalStudioManager.gd (Autoload)
extends Node

signal rival_news_posted(headline: String, is_major: bool)
signal rival_car_released(conglomerate: String, subsidiary: String, car_data: Dictionary)

# Rival conglomerate colors (matches MapBuildingManager)
const CONGLOMERATE_COLORS := {
	"FORD": Color(0.15, 0.45, 0.90),
	"CHRYSLER": Color(0.88, 0.22, 0.22),
	"GM": Color(0.20, 0.65, 0.85),
	"AMC": Color(0.92, 0.62, 0.15)
}

var all_rival_entries: Array[Dictionary] = []
var active_rival_pitches: Array[Dictionary] = [] # Projects currently in rival R&D/Pitch studios
var released_rival_cars: Array[Dictionary] = []

func _ready() -> void:
	_load_all_rival_csvs("res://data/rivals/")
	if has_node("/root/TimeManager"):
		TimeManager.month_ticked.connect(_on_month_ticked)

func _load_all_rival_csvs(folder_path: String) -> void:
	var dir := DirAccess.open(folder_path)
	if not dir:
		push_warning("Rivals folder not found: " + folder_path)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		# Handle both raw .csv and Godot's exported .csv.import references cleanly
		if not dir.current_is_dir() and file_name.ends_with(".csv"):
			_parse_rival_csv(folder_path + file_name)
		file_name = dir.get_next()

func _parse_rival_csv(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return
	var headers := file.get_csv_line()
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < headers.size() or row[0].strip_edges() == "":
			continue
		var entry: Dictionary = {}
		for i in range(headers.size()):
			var k := headers[i].strip_edges()
			var v := row[i].strip_edges()
			if k in ["year", "month", "hp", "style", "mpg", "price", "hype_impact"]:
				entry[k] = int(v)
			else:
				entry[k] = v
		entry["status"] = "PENDING"
		all_rival_entries.append(entry)

func _on_month_ticked(month: int, year: int, _date_str: String) -> void:
	var current_abs_months: int = (year * 12) + month

	for entry in all_rival_entries:
		var target_abs_months: int = (entry["year"] * 12) + entry["month"]
		var months_until: int = target_abs_months - current_abs_months

		# 1. Start Rival Pitch / Development 5 months before scheduled release
		if entry["status"] == "PENDING" and months_until <= 5 and months_until > 0:
			entry["status"] = "IN_DEV"
			active_rival_pitches.append(entry)

			if entry["type"] == "CAR":
				var leak_headline := "DETROIT RUMOR: %s'S %s DIVISION GREENLIGHTS NEW %s (%s) PROJECT..." % [
					entry["conglomerate"],
					entry["subsidiary"].to_upper(),
					entry["name"].to_upper(),
					entry["body_class"].to_upper()
				]
				emit_signal("rival_news_posted", leak_headline, false)

		# 2. Official Release Month
		elif entry["status"] != "RELEASED" and months_until <= 0:
			entry["status"] = "RELEASED"
			active_rival_pitches.erase(entry)

			if entry["type"] == "RD":
				var rd_headline := "R&D BREAKTHROUGH: %s (%s) PATENTS %s (+%d HP)..." % [
					entry["subsidiary"].to_upper(),
					entry["conglomerate"],
					entry["name"].to_upper(),
					entry["hp"]
				]
				emit_signal("rival_news_posted", rd_headline, false)

			elif entry["type"] == "CAR":
				released_rival_cars.append(entry)
				var is_major: bool = entry["hype_impact"] >= 14
				var tag := "BREAKING SHOWROOM LAUNCH" if is_major else "AUTO NEWS"
				var car_headline := "%s: %s (%s) RELEASES %s — %d HP | %d MPG | $%d MSRP..." % [
					tag,
					entry["subsidiary"].to_upper(),
					entry["conglomerate"],
					entry["name"].to_upper(),
					entry["hp"],
					entry["mpg"],
					entry["price"]
				]
				emit_signal("rival_car_released", entry["conglomerate"], entry["subsidiary"], entry)
				emit_signal("rival_news_posted", car_headline, is_major)

				# Raise competition pressure in EconomyManager
				if has_node("/root/EconomyManager"):
					EconomyManager.prev_competition = EconomyManager.competition
					EconomyManager.competition = clamp(EconomyManager.competition + int(ceil(entry["hype_impact"] / 4.0)), 0, 100)
					EconomyManager.emit_signal("stats_updated")
