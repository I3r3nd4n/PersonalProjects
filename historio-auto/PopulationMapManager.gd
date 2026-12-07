# PopulationMapManager.gd (Autoload)
extends Node

# Calibrated to your 1920x1080 US map coordinates
# pop_millions: metro reach | income_mult: buying power | region: market preference
var metro_centers: Array[Dictionary] = [
	{"name": "New York / Tri-State",   "pos": Vector2(1715, 395), "pop": 16.5, "income": 1.25, "region": "NORTHEAST"},
	{"name": "Los Angeles Basin",      "pos": Vector2(235, 675),  "pop": 8.5,  "income": 1.30, "region": "WEST"},
	{"name": "Chicagoland",            "pos": Vector2(1265, 415), "pop": 7.8,  "income": 1.18, "region": "MIDWEST"},
	{"name": "Detroit / Great Lakes",  "pos": Vector2(1410, 385), "pop": 6.2,  "income": 1.22, "region": "MIDWEST"},
	{"name": "Washington / Baltimore", "pos": Vector2(1635, 480), "pop": 5.9,  "income": 1.20, "region": "NORTHEAST"},
	{"name": "San Francisco Bay Area", "pos": Vector2(170, 505),  "pop": 4.8,  "income": 1.28, "region": "WEST"},
	{"name": "Cleveland / Ohio Valley","pos": Vector2(1465, 425), "pop": 4.5,  "income": 1.10, "region": "MIDWEST"},
	{"name": "Dallas / Fort Worth",    "pos": Vector2(1010, 795), "pop": 3.4,  "income": 1.05, "region": "SOUTH"},
	{"name": "St. Louis / Heartland",  "pos": Vector2(1195, 535), "pop": 3.1,  "income": 1.02, "region": "MIDWEST"},
	{"name": "Atlanta / Piedmont",     "pos": Vector2(1450, 695), "pop": 2.9,  "income": 0.98, "region": "SOUTH"},
	{"name": "Minneapolis / Twin Cities","pos": Vector2(1130, 315),"pop": 2.6, "income": 1.08, "region": "MIDWEST"},
	{"name": "Seattle / Puget Sound",  "pos": Vector2(280, 120),  "pop": 2.2,  "income": 1.12, "region": "WEST"},
	{"name": "Miami / South Florida",  "pos": Vector2(1590, 955), "pop": 2.1,  "income": 1.15, "region": "SOUTH"},
	{"name": "New Orleans / Gulf",     "pos": Vector2(1215, 865), "pop": 1.9,  "income": 0.95, "region": "SOUTH"},
	{"name": "Denver / Front Range",   "pos": Vector2(745, 505),  "pop": 1.6,  "income": 1.04, "region": "WEST"},
	{"name": "Salt Lake / Intermountain","pos": Vector2(505, 445),"pop": 1.1,  "income": 0.96, "region": "WEST"}
]

# Evaluates any 1920x1080 map coordinate (returns nearest city, reachable population, and sales multiplier)
func evaluate_location(map_pos: Vector2) -> Dictionary:
	var nearest_city := "Rural Territory"
	var nearest_dist := 99999.0
	var nearest_region := "MIDWEST"
	var effective_pop := 0.25 # Baseline rural population (in millions)
	var weighted_income := 0.85

	for metro in metro_centers:
		var dist: float = map_pos.distance_to(metro["pos"])
		if dist < nearest_dist:
			nearest_dist = dist
			nearest_city = metro["name"]
			nearest_region = metro["region"]

		# Influence radius of 220 pixels around each metro hub
		if dist < 220.0:
			var falloff: float = 1.0 - (dist / 220.0)
			effective_pop += metro["pop"] * (falloff * falloff)
			weighted_income = max(weighted_income, lerpf(0.90, metro["income"], falloff))

	# Calculate monthly dealership revenue potential based on reachable population & income
	var est_monthly_sales: int = int(effective_pop * weighted_income * 42000.0)

	return {
		"nearest_city": nearest_city if nearest_dist < 140.0 else "Rural (" + nearest_city + " Region)",
		"region": nearest_region,
		"reachable_pop_m": snappedf(effective_pop, 0.1),
		"income_mult": snappedf(weighted_income, 0.02),
		"est_monthly_revenue": est_monthly_sales
	}
