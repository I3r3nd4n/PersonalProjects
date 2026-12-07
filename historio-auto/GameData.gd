# GameData.gd (Autoload)
extends Node

signal tech_unlocked(tech_id: String)
signal research_progressed(tech_id: String, current_months: int, total_months: int)

# Parsed CSV dictionaries
var tech_tree: Dictionary = {}        # tech_id -> Dictionary of row data
var unlocked_techs: Array[String] = [] # Starting unlocked techs populated from 1957 baseline or unlocks
var active_research_id: String = ""
var active_research_months: int = 0

const NUMERIC_COLUMNS := [
	"year_available",
	"cost_monthly",
	"months_to_research",
	"months_required",
	"grid_x",
	"grid_y",
	"hp_bonus",
	"style_bonus",
	"mpg_bonus",
	"mpg_delta",
	"displacement_ci",
	"gm_favor_delta",
	"gm_risk"
]

func _ready() -> void:
	load_rd_csv("res://data/rd_tech_tree.csv")
	if has_node("/root/TimeManager"):
		TimeManager.month_ticked.connect(_on_month_ticked)

func load_rd_csv(path: String) -> void:
	if not FileAccess.file_exists(path):
		push_warning("CSV file not found at: " + path)
		return

	var file := FileAccess.open(path, FileAccess.READ)
	var headers := file.get_csv_line()
	for i in range(headers.size()):
		headers[i] = headers[i].strip_edges().lstrip("\ufeff")

	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() < headers.size() or row[0].strip_edges() == "":
			continue

		var entry: Dictionary = {}
		for i in range(headers.size()):
			var key := headers[i]
			var val := row[i].strip_edges()
			if key in NUMERIC_COLUMNS:
				entry[key] = int(val) if val.is_valid_int() else 0
			else:
				entry[key] = val

		var tid: String = str(entry.get("tech_id", "")).strip_edges()
		if tid != "":
			tech_tree[tid] = entry

	print("[GameData] Loaded ", tech_tree.size(), " R&D nodes from ", path)

func _get_current_year() -> int:
	if has_node("/root/TimeManager"):
		if TimeManager.get("current_year") != null:
			return int(TimeManager.current_year)
		if TimeManager.get("year") != null:
			return int(TimeManager.year)
	return 1957

func start_research(tech_id: String) -> void:
	if active_research_id == tech_id:
		print("[R&D] Already researching: ", tech_id)
		return
	if tech_id in unlocked_techs:
		print("[R&D] Already unlocked: ", tech_id)
		return
	if not tech_tree.has(tech_id):
		print("[R&D] Missing tech_id in tech_tree: ", tech_id)
		return

	var tech: Dictionary = tech_tree[tech_id]

	# 1. Verify historical release year
	var cur_year: int = _get_current_year()
	var req_year: int = int(tech.get("year_available", 1957))
	if cur_year < req_year:
		print("[R&D] Locked until ", req_year, " (current year: ", cur_year, ")")
		return

	# 2. Verify prerequisite (allowing "NONE" or empty for root nodes)
	var prereq: String = str(tech.get("prereq_id", "NONE")).strip_edges()
	if prereq != "" and prereq.to_upper() != "NONE" and not (prereq in unlocked_techs):
		print("[R&D] Missing prerequisite: '", prereq, "'")
		return

	# 3. Verify division capital can cover at least 1 month of R&D
	var monthly_cost: int = int(tech.get("cost_monthly", 0))
	if has_node("/root/EconomyManager"):
		var funds: Variant = EconomyManager.get("capital") if EconomyManager.get("capital") != null else EconomyManager.get("cash")
		if funds != null and float(funds) < float(monthly_cost):
			print("[R&D] Insufficient capital ($", funds, ") for $", monthly_cost, "/mo")
			return

	var total_months: int = int(tech.get("months_to_research", tech.get("months_required", 6)))
	active_research_id = tech_id
	active_research_months = 0
	print("[R&D] Started researching: ", tech_id, " (", total_months, " months @ $", monthly_cost, "/mo)")
	emit_signal("research_progressed", active_research_id, 0, total_months)

func _on_month_ticked(_year: int, _month: int, _month_name: Variant = "") -> void:
	if active_research_id == "" or not tech_tree.has(active_research_id):
		return

	var tech: Dictionary = tech_tree[active_research_id]
	var total_months: int = int(tech.get("months_to_research", tech.get("months_required", 6)))
	var monthly_cost: int = int(tech.get("cost_monthly", 0))

	# Deduct monthly R&D cost if EconomyManager tracks capital/cash
	if monthly_cost > 0 and has_node("/root/EconomyManager"):
		if EconomyManager.get("capital") != null:
			EconomyManager.capital -= monthly_cost
			EconomyManager.stats_updated.emit()
		elif EconomyManager.get("cash") != null:
			EconomyManager.cash -= monthly_cost
			EconomyManager.stats_updated.emit()

	active_research_months += 1
	emit_signal("research_progressed", active_research_id, active_research_months, total_months)

	if active_research_months >= total_months:
		unlocked_techs.append(active_research_id)

		# Apply GM Corporate Favor impact when the tech completes
		var gm_delta: int = int(tech.get("gm_favor_delta", 0))
		if gm_delta != 0 and has_node("/root/EconomyManager"):
			EconomyManager.gm_favor = clampi(EconomyManager.gm_favor + gm_delta, 0, 100)
			EconomyManager.stats_updated.emit()

		var finished_id: String = active_research_id
		active_research_id = ""
		active_research_months = 0
		emit_signal("tech_unlocked", finished_id)

func get_unlocked_by_category(category: String) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for id in unlocked_techs:
		if tech_tree.has(id) and str(tech_tree[id].get("category", "")).to_lower() == category.to_lower():
			results.append(tech_tree[id])
	return results
