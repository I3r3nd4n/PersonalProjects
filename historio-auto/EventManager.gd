# EventManager.gd (Autoload)
extends Node

signal event_triggered(headline: String, is_breaking: bool)

# Global active modifiers applied to Economy & Sales
var current_cost_mult: float = 1.0
var current_sales_mult: float = 1.0
var employment_index: int = 100   # 100 = normal labor supply
var brand_hype: int = 50           # 0 to 100

var historical_events: Array[Dictionary] = []
var active_modifiers: Array[Dictionary] = [] # Tracks temporary event durations

# Random regional events pool (US map occurrences)
var random_event_pool: Array[Dictionary] = [
	{"title": "Steel Mill Shortage in Pittsburgh", "headline": "ALERT: PITTSBURGH STEEL BOTTLENECK RAISES BODY STAMPING COSTS +12% FOR 3 MONTHS...", "cost_mult": 1.12, "emp": -2, "hype": 0, "sales_mult": 1.0, "months": 3},
	{"title": "Woodward Avenue Street Race Buzz", "headline": "STREET SCENE: DETROIT WOODWARD CRUISERS RAVE OVER PONTIAC TORQUE — BRAND HYPE +10!...", "cost_mult": 1.0, "emp": 0, "hype": 10, "sales_mult": 1.08, "months": 2},
	{"title": "California Freeway Expansion", "headline": "WEST COAST BOOM: NEW LOS ANGELES INTERSTATES DRIVE CONVERTIBLE & HARDTOP DEMAND...", "cost_mult": 1.0, "emp": 2, "hype": 5, "sales_mult": 1.12, "months": 4},
	{"title": "Railroad Freight Strike", "headline": "LOGISTICS DELAY: RAIL STRIKE SLOWS DEALERSHIP DELIVERIES ACROSS THE HEARTLAND...", "cost_mult": 1.08, "emp": -3, "hype": -2, "sales_mult": 0.90, "months": 2},
	{"title": "Car & Driver Track Test Praise", "headline": "PRESS RAVE: AUTOMOTIVE MAGAZINES CROWN PONTIAC KING OF THE QUARTER-MILE — HYPE SURGES...", "cost_mult": 1.0, "emp": 0, "hype": 14, "sales_mult": 1.15, "months": 3}
]

func _ready() -> void:
	load_historical_csv("res://data/historical_events.csv")
	if has_node("/root/TimeManager"):
		TimeManager.month_ticked.connect(_on_month_ticked)
	call_deferred("_trigger_initial_events")

func _trigger_initial_events() -> void:
	var start_year: int = int(TimeManager.current_year) if has_node("/root/TimeManager") and TimeManager.get("current_year") != null else 1957
	var start_month: int = int(TimeManager.current_month) if has_node("/root/TimeManager") and TimeManager.get("current_month") != null else 1
	for evt in historical_events:
		if int(evt.get("year", 0)) == start_year and int(evt.get("month", 0)) == start_month:
			var headline: String = str(evt.get("headline", evt.get("title", "NEWS FLASH")))
			var is_breaking: bool = str(evt.get("is_breaking", "TRUE")).to_upper() == "TRUE"
			emit_signal("event_triggered", headline, is_breaking)
			return
	emit_signal("event_triggered", "1957 AUTOMOTIVE OUTLOOK: BUNKIE KNUDSEN TAKES COMMAND AT PONTIAC MOTOR DIVISION — DETROIT EYES NEW PERFORMANCE ERA...", false)

func load_historical_csv(path: String) -> void:
	if not FileAccess.file_exists(path):
		push_warning("Historical events CSV not found: " + path)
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
			var k := headers[i]
			var v := row[i].strip_edges()
			if k in ["year", "month", "employment_delta", "hype_delta", "gm_favor_delta"]:
				entry[k] = int(v) if v.is_valid_int() else 0
			elif k in ["cost_mult", "sales_mult"]:
				entry[k] = float(v) if v.is_valid_float() else 1.0
			else:
				entry[k] = v
		historical_events.append(entry)
	print("[EventManager] Loaded ", historical_events.size(), " historical events.")

func _on_month_ticked(year: int, month: int, _month_name: Variant = "") -> void:
	# 1. Tick down active temporary modifiers
	for i in range(active_modifiers.size() - 1, -1, -1):
		active_modifiers[i]["months_left"] -= 1
		if active_modifiers[i]["months_left"] <= 0:
			active_modifiers.remove_at(i)
	_recalculate_totals()

	# 2. Check Historical CSV Events for exact Year & Month
	for evt in historical_events:
		if int(evt.get("year", 0)) == year and int(evt.get("month", 0)) == month:
			var headline: String = str(evt.get("headline", evt.get("title", "NEWS FLASH")))
			var cost_mult: float = float(evt.get("cost_mult", 1.0))
			var emp_delta: int = int(evt.get("employment_delta", 0))
			var hype_delta: int = int(evt.get("hype_delta", 0))
			var sales_mult: float = float(evt.get("sales_mult", 1.0))
			var is_breaking: bool = str(evt.get("is_breaking", "TRUE")).to_upper() == "TRUE"

			_apply_event(headline, cost_mult, emp_delta, hype_delta, sales_mult, 6, is_breaking)

			# Apply GM Corporate Favor impact from the new CSV column
			var gm_delta: int = int(evt.get("gm_favor_delta", 0))
			if gm_delta != 0 and has_node("/root/EconomyManager"):
				EconomyManager.gm_favor = clampi(EconomyManager.gm_favor + gm_delta, 0, 100)
				EconomyManager.stats_updated.emit()

	# 3. 22% chance each month for a Random US Event around the map
	if randf() < 0.22 and not random_event_pool.is_empty():
		var rnd: Dictionary = random_event_pool.pick_random()
		_apply_event(rnd["headline"], rnd["cost_mult"], rnd["emp"], rnd["hype"], rnd["sales_mult"], rnd["months"], false)

func _apply_event(headline: String, cost_m: float, emp_d: int, hype_d: int, sales_m: float, duration_mo: int, is_breaking: bool) -> void:
	employment_index = clamp(employment_index + emp_d, 40, 150)
	brand_hype = clamp(brand_hype + hype_d, 0, 100)
	active_modifiers.append({
		"cost_mult": cost_m,
		"sales_mult": sales_m,
		"months_left": duration_mo
	})
	_recalculate_totals()
	emit_signal("event_triggered", headline, is_breaking)

func _recalculate_totals() -> void:
	var c_mult := 1.0
	var s_mult := 1.0
	for mod in active_modifiers:
		c_mult *= mod["cost_mult"]
		s_mult *= mod["sales_mult"]
	current_cost_mult = c_mult
	current_sales_mult = s_mult
