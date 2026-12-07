# EnemyAIManager.gd (Autoload)
extends Node

signal ai_placed_building(company_id: String, b_type: String, map_pos: Vector2, color: Color)
signal ai_launched_car(company_name: String, car_name: String, hp: int)

var companies: Dictionary = {
	"PONTIAC":  {"name": "Pontiac (You)", "color": Color(0.18, 0.72, 0.35), "cash": 4500000, "tech_lvl": 1, "market_share": 8.5},
	"FORD":     {"name": "Ford Motor Co.", "color": Color(0.15, 0.45, 0.90), "cash": 12000000, "tech_lvl": 1, "market_share": 28.0},
	"CHRYSLER": {"name": "Chrysler Corp.", "color": Color(0.88, 0.22, 0.22), "cash": 8500000, "tech_lvl": 1, "market_share": 16.5},
	"AMC":      {"name": "American Motors", "color": Color(0.92, 0.62, 0.15), "cash": 3200000, "tech_lvl": 1, "market_share": 6.0}
}

# Exact 1920x1080 pixel coordinates aligned to the highway intersections on your map
var us_city_coords: Array[Vector2] = [
	Vector2(1410, 385), # Detroit / Pontiac
	Vector2(1265, 415), # Chicago
	Vector2(1465, 425), # Cleveland / Toledo
	Vector2(1715, 395), # New York / Newark
	Vector2(1635, 480), # Washington D.C. / Baltimore
	Vector2(1450, 695), # Atlanta
	Vector2(1590, 955), # Miami
	Vector2(1010, 795), # Dallas / Fort Worth
	Vector2(1215, 865), # New Orleans
	Vector2(1195, 535), # St. Louis
	Vector2(1130, 315), # Minneapolis / St. Paul
	Vector2(745, 505),  # Denver
	Vector2(505, 445),  # Salt Lake City
	Vector2(235, 675),  # Los Angeles
	Vector2(170, 505),  # San Francisco / Bay Area
	Vector2(280, 120)   # Seattle / Tacoma
]

var ai_car_models: Dictionary = {
	"FORD":     ["Fairlane 500", "Galaxie 500XL", "Mustang GT 289", "Torino Cobra 428"],
	"CHRYSLER": ["Plymouth Fury", "Dodge Polara 413", "Plymouth Road Runner 383", "Dodge Charger R/T 426"],
	"AMC":      ["Rambler American", "Marlin Fastback", "AMX 390", "Javelin SST"]
}

func _ready() -> void:
	if has_node("/root/TimeManager"):
		TimeManager.month_ticked.connect(_on_month_ticked)

func _on_month_ticked(_month: int, _year: int, _date_str: String) -> void:
	for comp_id in ["FORD", "CHRYSLER", "AMC"]:
		var comp: Dictionary = companies[comp_id]
		# Monthly AI income
		comp["cash"] += int(comp["market_share"] * 35000)

		# 1. AI R&D Tech Advancement (~18% chance per month)
		if randf() < 0.18 and comp["cash"] >= 600000:
			comp["cash"] -= 600000
			comp["tech_lvl"] += 1
			var models: Array = ai_car_models[comp_id]
			var model_name: String = models[min(comp["tech_lvl"] - 1, models.size() - 1)]
			var hp: int = 210 + (comp["tech_lvl"] * 45)
			emit_signal("ai_launched_car", comp["name"], model_name, hp)

		# 2. AI Map Expansion: Place F, D, or C square on a highway hub (~25% chance per month)
		if randf() < 0.25:
			var roll := randf()
			var b_type := "D" # Dealership (most common)
			var cost := 250000
			if roll < 0.20:
				b_type = "F" # Factory
				cost = 1200000
			elif roll < 0.32:
				b_type = "C" # Corporate Office
				cost = 600000

			if comp["cash"] >= cost:
				comp["cash"] -= cost
				var base_city: Vector2 = us_city_coords.pick_random()
				# Small offset so multiple buildings in the same city cluster around the hub without stacking invisibly
				var jitter := Vector2(randf_range(-16, 16), randf_range(-16, 16))
				emit_signal("ai_placed_building", comp_id, b_type, base_city + jitter, comp["color"])
