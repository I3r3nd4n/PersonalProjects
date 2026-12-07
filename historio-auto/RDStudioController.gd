# RDStudioController.gd
extends Control

@onready var active_project_label: Label = $TopHeaderBar/HBoxContainer/ActiveProjectLabel
@onready var research_bar: ProgressBar = $TopHeaderBar/HBoxContainer/ResearchBar
@onready var budget_label: Label = $TopHeaderBar/HBoxContainer/BudgetLabel
@onready var btn_close: Button = $TopHeaderBar/HBoxContainer/BtnClose

@onready var filter_bar: HBoxContainer = $CategoryFilterBar
@onready var tech_canvas: Control = $TechTreeCanvas
@onready var pan_container: Control = $TechTreeCanvas/TreePanContainer
@onready var lines_layer: Node2D = $TechTreeCanvas/TreePanContainer/ConnectionLines
@onready var nodes_container: Control = $TechTreeCanvas/TreePanContainer/NodesContainer

@onready var sketch_title: Label = $SketchSidebar/VBoxContainer/SketchTitle
@onready var details_text: RichTextLabel = $SketchSidebar/VBoxContainer/TechDetailsText

const NODE_SIZE := Vector2(230, 76)
const MAX_CANVAS_WIDTH := 3150.0
const MAX_CANVAS_HEIGHT := 850.0

var _spawned_buttons: Dictionary = {} # tech_id -> Button
var _selected_tech_id: String = ""
var _current_filter: String = "All"
var _is_panning: bool = false

func _ready() -> void:
	btn_close.pressed.connect(func(): visible = false)

	# Ensure blueprint containers pass mouse clicks through to the tech buttons
	tech_canvas.mouse_filter = Control.MOUSE_FILTER_PASS
	pan_container.mouse_filter = Control.MOUSE_FILTER_PASS
	nodes_container.mouse_filter = Control.MOUSE_FILTER_PASS

	_connect_filter_buttons()

	GameData.research_progressed.connect(_on_research_progressed)
	GameData.tech_unlocked.connect(_on_tech_unlocked)

	build_tech_tree()

func _connect_filter_buttons() -> void:
	for btn in filter_bar.get_children():
		if btn is Button:
			var filter_label: String = btn.text.strip_edges()
			if filter_label == "":
				filter_label = btn.name.replace("Btn", "").replace("_", " ").strip_edges()
				if filter_label == "":
					filter_label = "All"
				btn.text = filter_label
			btn.pressed.connect(func(): _apply_category_filter(filter_label))

func _apply_category_filter(category_name: String) -> void:
	var clean_filter: String = category_name.strip_edges()
	_current_filter = clean_filter if clean_filter != "" else "All"
	pan_container.position = Vector2.ZERO
	build_tech_tree()

# Right/Middle-Click Drag, Mouse Wheel horizontal scroll, and Arrow/WASD keys pan the blueprint
func _input(event: InputEvent) -> void:
	if not visible or not is_instance_valid(tech_canvas):
		return

	if event is InputEventMouseButton:
		if tech_canvas.get_global_rect().has_point(event.global_position):
			if event.button_index in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
				_is_panning = event.pressed
			elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
				_pan_by(Vector2(140.0, 0.0))
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
				_pan_by(Vector2(-140.0, 0.0))

	elif event is InputEventMouseMotion and _is_panning:
		_pan_by(event.relative)

	elif event is InputEventKey and event.pressed:
		if event.keycode in [KEY_RIGHT, KEY_D]:
			_pan_by(Vector2(-180.0, 0.0))
		elif event.keycode in [KEY_LEFT, KEY_A]:
			_pan_by(Vector2(180.0, 0.0))
		elif event.keycode in [KEY_DOWN, KEY_S]:
			_pan_by(Vector2(0.0, -120.0))
		elif event.keycode in [KEY_UP, KEY_W]:
			_pan_by(Vector2(0.0, 120.0))

func _pan_by(delta: Vector2) -> void:
	var view_w: float = maxf(tech_canvas.size.x, 800.0)
	var view_h: float = maxf(tech_canvas.size.y, 500.0)
	var min_x: float = minf(-MAX_CANVAS_WIDTH + view_w - 100.0, -2200.0)
	var min_y: float = minf(-MAX_CANVAS_HEIGHT + view_h - 80.0, -400.0)

	pan_container.position += delta
	pan_container.position.x = clampf(pan_container.position.x, min_x, 120.0)
	pan_container.position.y = clampf(pan_container.position.y, min_y, 100.0)

func _is_prereq_met(prereq_raw: Variant) -> bool:
	var prereq: String = str(prereq_raw).strip_edges()
	return prereq == "" or prereq.to_upper() == "NONE" or (prereq in GameData.unlocked_techs)

func _get_current_year() -> int:
	if TimeManager.get("year") != null:
		return int(TimeManager.year)
	if TimeManager.get("current_year") != null:
		return int(TimeManager.current_year)
	return 1957

func build_tech_tree() -> void:
	for child in nodes_container.get_children():
		child.queue_free()
	for line in lines_layer.get_children():
		line.queue_free()
	_spawned_buttons.clear()

	# 1. Spawn Tech Buttons from CSV data
	for tech_id in GameData.tech_tree:
		var data: Dictionary = GameData.tech_tree[tech_id]
		var cat: String = str(data.get("category", "All")).strip_edges()
		if _current_filter.to_lower() != "all" and cat.to_lower() != _current_filter.to_lower():
			continue

		var btn := Button.new()
		btn.size = NODE_SIZE
		btn.position = Vector2(float(data.get("grid_x", 0)), float(data.get("grid_y", 0)))
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		var months: int = int(data.get("months_to_research", data.get("months_required", 6)))
		btn.text = "%s\n(%d) • %d Mo" % [
			str(data.get("name", "Unknown")),
			int(data.get("year_available", 1957)),
			months
		]
		btn.pressed.connect(func(): _on_node_clicked(tech_id))
		btn.mouse_entered.connect(func(): _inspect_tech(tech_id))

		nodes_container.add_child(btn)
		_spawned_buttons[tech_id] = btn

	# 2. Draw Prerequisite Lines between spawned nodes
	for tech_id in _spawned_buttons:
		var data: Dictionary = GameData.tech_tree[tech_id]
		var prereq: String = str(data.get("prereq_id", "NONE")).strip_edges()
		if prereq != "" and prereq.to_upper() != "NONE" and _spawned_buttons.has(prereq):
			var start_btn: Button = _spawned_buttons[prereq]
			var end_btn: Button = _spawned_buttons[tech_id]

			var line := Line2D.new()
			line.width = 3.0
			line.default_color = Color(0.85, 0.92, 1.0, 0.85) # Blueprint chalk white
			line.add_point(start_btn.position + Vector2(NODE_SIZE.x, NODE_SIZE.y * 0.5))
			line.add_point(end_btn.position + Vector2(0, NODE_SIZE.y * 0.5))
			lines_layer.add_child(line)

	_refresh_node_states()

func _refresh_node_states() -> void:
	var cur_year: int = _get_current_year()
	for tech_id in _spawned_buttons:
		var btn: Button = _spawned_buttons[tech_id]
		var data: Dictionary = GameData.tech_tree[tech_id]
		var prereq_ok: bool = _is_prereq_met(data.get("prereq_id", "NONE"))
		var year_ok: bool = cur_year >= int(data.get("year_available", 1957))

		if tech_id in GameData.unlocked_techs:
			btn.modulate = Color(0.45, 1.0, 0.55) # Unlocked Green
		elif tech_id == GameData.active_research_id:
			btn.modulate = Color(1.0, 0.85, 0.3)  # Active Gold
		elif prereq_ok and year_ok:
			btn.modulate = Color(1.0, 1.0, 1.0)   # Available White
		elif prereq_ok and not year_ok:
			btn.modulate = Color(0.75, 0.82, 0.95) # Future Year (Prereq Met)
		else:
			btn.modulate = Color(0.5, 0.55, 0.65) # Locked Dim Blue

func _on_node_clicked(tech_id: String) -> void:
	print("[UI] Clicked tech node: ", tech_id)
	_inspect_tech(tech_id)
	GameData.start_research(tech_id)
	_refresh_node_states()

func _inspect_tech(tech_id: String) -> void:
	_selected_tech_id = tech_id
	var d: Dictionary = GameData.tech_tree[tech_id]
	sketch_title.text = str(d.get("name", "UNKNOWN")).to_upper()
	var months: int = int(d.get("months_to_research", d.get("months_required", 6)))
	var gm_delta: int = int(d.get("gm_favor_delta", 0))
	var gm_sign: String = "+" if gm_delta >= 0 else ""

	details_text.text = """[b]Category:[/b] %s
[b]Historical Year:[/b] %d
[b]Monthly Cost:[/b] $%d
[b]Duration:[/b] %d Months
[b]HP Gain:[/b] +%d HP | [b]Style:[/b] +%d | [b]MPG:[/b] %+d
[b]GM Corporate Favor:[/b] %s%d%%

%s""" % [
	str(d.get("category", "General")),
	int(d.get("year_available", 1957)),
	int(d.get("cost_monthly", 0)),
	months,
	int(d.get("hp_bonus", 0)),
	int(d.get("style_bonus", 0)),
	int(d.get("mpg_bonus", 0)),
	gm_sign,
	gm_delta,
	str(d.get("description", ""))
]

func _on_research_progressed(tech_id: String, current_mo: int, total_mo: int) -> void:
	var d: Dictionary = GameData.tech_tree[tech_id]
	active_project_label.text = "ACTIVE: %s (%d/%d Mo)" % [str(d.get("name", tech_id)), current_mo, total_mo]
	budget_label.text = "BUDGET: $%dk/mo" % int(float(d.get("cost_monthly", 0)) / 1000.0)
	research_bar.max_value = total_mo
	research_bar.value = current_mo

func _on_tech_unlocked(_tech_id: String) -> void:
	active_project_label.text = "ACTIVE: None (Research Complete!)"
	research_bar.value = 0
	_refresh_node_states()
