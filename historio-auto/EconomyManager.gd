# EconomyManager.gd (Autoload)
extends Node

signal stats_updated

# Current Player Metrics
var cash: float = 4500000.0
var net_revenue: float = 350000.0
var hype: int = 50               # 0 - 100%
var gm_favor: int = 65           # 0 - 100% (Drops when using 330ci loopholes)
var competition: int = 45        # 0 - 100% (Rises as Ford/Chrysler/AMC launch cars)
var brand_loyalty: int = 55      # 0 - 100%

# Previous Month Snapshot (for ▲ / ▼ trend arrows in MainHUDController)
var prev_cash: float = 4500000.0
var prev_revenue: float = 350000.0
var prev_hype: int = 50
var prev_gm_favor: int = 65
var prev_competition: int = 45
var prev_brand_loyalty: int = 55

# Monthly Building Upkeep & Factory Production Bonuses
const UPKEEP_FACTORY: float = 85000.0
const UPKEEP_DEALERSHIP: float = 18000.0
const UPKEEP_OFFICE: float = 35000.0

func _ready() -> void:
	if has_node("/root/TimeManager"):
		TimeManager.month_ticked.connect(_on_month_ticked)
	if has_node("/root/EnemyAIManager"):
		EnemyAIManager.ai_launched_car.connect(_on_ai_launched_car)
	if has_node("/root/EventManager"):
		EventManager.event_triggered.connect(_on_event_triggered)

func _on_month_ticked(_month: int, _year: int, _date_str: String) -> void:
	# 1. Snapshot last month's values before recalculating
	prev_cash = cash
	prev_revenue = net_revenue
	prev_hype = hype
	prev_gm_favor = gm_favor
	prev_competition = competition
	prev_brand_loyalty = brand_loyalty

	# 2. Sync Hype from EventManager if modified by historical/random events
	if has_node("/root/EventManager"):
		hype = clamp(EventManager.brand_hype, 0, 100)

	# 3. Pull global multipliers from EventManager
	var sales_mult: float = EventManager.current_sales_mult if has_node("/root/EventManager") else 1.0
	var cost_mult: float = EventManager.current_cost_mult if has_node("/root/EventManager") else 1.0

	# 4. Evaluate placed Pontiac Dealerships, Factories, and Offices via PopulationMapManager
	var dealership_revenue: float = 0.0
	var building_upkeep: float = 0.0
	var factory_count: int = 0
	var office_count: int = 0

	var buildings_node := get_tree().root.find_child("BuildingsLayer", true, false)
	if buildings_node and "placed_buildings" in buildings_node:
		for b in buildings_node.placed_buildings:
			if b["company"] != "PONTIAC":
				continue

			match b["type"]:
				"D":
					building_upkeep += UPKEEP_DEALERSHIP
					if has_node("/root/PopulationMapManager"):
						# Convert local centered position back to 1920x1080 map coordinates
						var map_coord: Vector2 = b["pos"] + Vector2(960, 540)
						var loc_data: Dictionary = PopulationMapManager.evaluate_location(map_coord)
						dealership_revenue += float(loc_data["est_monthly_revenue"])
					else:
						dealership_revenue += 65000.0
				"F":
					factory_count += 1
					building_upkeep += UPKEEP_FACTORY
				"C":
					office_count += 1
					building_upkeep += UPKEEP_OFFICE

	# Factories boost total production capacity & sales throughput (+12% per factory)
	var production_mult: float = 1.0 + (factory_count * 0.12)
	# Regional Corporate Offices reduce administrative overhead & boost regional hype
	var office_efficiency: float = max(0.75, 1.0 - (office_count * 0.04))

	# 5. Calculate Total Income & Expenses
	var base_sales_income: float = (450000.0 + dealership_revenue + (hype * 4500.0) + (brand_loyalty * 3500.0)) * sales_mult * production_mult
	var competition_drag: float = competition * 2800.0
	var fixed_overhead: float = (260000.0 + building_upkeep) * cost_mult * office_efficiency

	# Subtract active R&D monthly spend if researching
	var rd_expense: float = 0.0
	if has_node("/root/GameData") and GameData.active_research_id != "":
		var active_tech: Dictionary = GameData.tech_tree.get(GameData.active_research_id, {})
		rd_expense = float(active_tech.get("cost_monthly", 0))

	net_revenue = base_sales_income - competition_drag - fixed_overhead - rd_expense
	cash += net_revenue

	# Sync with EnemyAIManager's Pontiac cash entry
	if has_node("/root/EnemyAIManager"):
		EnemyAIManager.companies["PONTIAC"]["cash"] = int(cash)

	# 6. Gradual monthly drift for Brand Loyalty
	if hype >= 65:
		brand_loyalty = clamp(brand_loyalty + 1, 0, 100)
	elif hype <= 30:
		brand_loyalty = clamp(brand_loyalty - 1, 0, 100)

	emit_signal("stats_updated")

func spend_cash(amount: float) -> bool:
	if cash < amount:
		return false
	prev_cash = cash
	cash -= amount
	if has_node("/root/EnemyAIManager"):
		EnemyAIManager.companies["PONTIAC"]["cash"] = int(cash)
	emit_signal("stats_updated")
	return true

func adjust_gm_favor(delta: int) -> void:
	prev_gm_favor = gm_favor
	gm_favor = clamp(gm_favor + delta, 0, 100)
	emit_signal("stats_updated")

func adjust_hype(delta: int) -> void:
	prev_hype = hype
	hype = clamp(hype + delta, 0, 100)
	if has_node("/root/EventManager"):
		EventManager.brand_hype = hype
	emit_signal("stats_updated")

func _on_ai_launched_car(_comp: String, _car: String, _hp: int) -> void:
	prev_competition = competition
	competition = clamp(competition + 4, 0, 100)
	emit_signal("stats_updated")

func _on_event_triggered(_headline: String, _is_breaking: bool) -> void:
	if has_node("/root/EventManager"):
		prev_hype = hype
		hype = clamp(EventManager.brand_hype, 0, 100)
	emit_signal("stats_updated")
