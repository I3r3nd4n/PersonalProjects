# MapBuildingManager.gd (Attach to WorldMap/BuildingsLayer)
extends Node2D

signal player_cash_changed(new_cash: int)
signal building_counts_changed(factories: int, dealerships: int, offices: int)

const MAP_CENTER := Vector2(960, 540)
const SQUARE_SIZE := Vector2(24, 24)
const BUILDING_COSTS := {"F": 1200000, "D": 250000, "C": 600000}

var active_build_type: String = "" # "", "F", "D", or "C"
var placed_buildings: Array[Dictionary] = []

func _ready() -> void:
	# Connect Enemy AI expansion to spawn rival squares on the map
	EnemyAIManager.ai_placed_building.connect(_on_ai_placed_building)

	# Spawn starting HQs at the Detroit/Pontiac hub (1410, 385 on 1920x1080 map)
	_spawn_building_square("PONTIAC", "C", Vector2(1410, 372) - MAP_CENTER, EnemyAIManager.companies["PONTIAC"]["color"])
	_spawn_building_square("FORD", "C", Vector2(1395, 392) - MAP_CENTER, EnemyAIManager.companies["FORD"]["color"])
	_spawn_building_square("CHRYSLER", "C", Vector2(1422, 392) - MAP_CENTER, EnemyAIManager.companies["CHRYSLER"]["color"])

func set_build_mode(b_type: String) -> void:
	active_build_type = b_type # Pass "F", "D", "C", or "" to cancel

func _unhandled_input(event: InputEvent) -> void:
	if active_build_type == "":
		return

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			active_build_type = "" # Right-click cancels placement
			return

		if event.button_index == MOUSE_BUTTON_LEFT:
			# Convert screen click into WorldMap local coordinates (works even when zoomed/panned)
			var local_click := get_local_mouse_position()
			_try_place_player_building(active_build_type, local_click)

func _try_place_player_building(b_type: String, local_pos: Vector2) -> void:
	var base_cost: int = BUILDING_COSTS[b_type]
	var final_cost: int = int(base_cost * EventManager.current_cost_mult)
	var player_cash: int = EnemyAIManager.companies["PONTIAC"]["cash"]

	if player_cash < final_cost:
		print("Insufficient funds! Need $", final_cost)
		return

	EnemyAIManager.companies["PONTIAC"]["cash"] -= final_cost
	emit_signal("player_cash_changed", EnemyAIManager.companies["PONTIAC"]["cash"])

	var pontiac_color: Color = EnemyAIManager.companies["PONTIAC"]["color"]
	_spawn_building_square("PONTIAC", b_type, local_pos, pontiac_color)
	_update_player_counts()

	# Hold Shift to place multiple in a row; otherwise exit build mode
	if not Input.is_key_pressed(KEY_SHIFT):
		active_build_type = ""

func _on_ai_placed_building(company_id: String, b_type: String, map_pos: Vector2, color: Color) -> void:
	# Convert 1920x1080 map coordinates to WorldMap's centered local space (-960 to +960)
	var centered_pos := map_pos - MAP_CENTER
	_spawn_building_square(company_id, b_type, centered_pos, color)

func _spawn_building_square(company_id: String, b_type: String, pos: Vector2, col: Color) -> void:
	var box := ColorRect.new()
	box.size = SQUARE_SIZE
	box.position = pos - (SQUARE_SIZE * 0.5)
	box.color = col
	box.tooltip_text = "%s — %s" % [EnemyAIManager.companies[company_id]["name"], _type_full_name(b_type)]

	# White border outline around the square
	var border := ReferenceRect.new()
	border.size = SQUARE_SIZE
	border.border_color = Color.WHITE
	border.border_width = 2.0
	border.editor_only = false
	box.add_child(border)

	# Bold F, D, or C letter centered inside the square
	var lbl := Label.new()
	lbl.text = b_type
	lbl.size = SQUARE_SIZE
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_font_size_override("font_size", 14)
	box.add_child(lbl)

	add_child(box)
	placed_buildings.append({"company": company_id, "type": b_type, "pos": pos})

func _type_full_name(t: String) -> String:
	match t:
		"F": return "Assembly Factory"
		"D": return "Franchise Dealership"
		"C": return "Corporate Regional Office"
	return "Building"

func _update_player_counts() -> void:
	var f := 0
	var d := 0
	var c := 0
	for b in placed_buildings:
		if b["company"] == "PONTIAC":
			if b["type"] == "F": f += 1
			elif b["type"] == "D": d += 1
			elif b["type"] == "C": c += 1
	emit_signal("building_counts_changed", f, d, c)
