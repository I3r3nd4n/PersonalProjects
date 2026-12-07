# PitchStudioController.gd
extends Control

@onready var btn_close: Button = $TopHeaderBar/HBoxContainer/BtnClose

# Left Configuration Panel
@onready var model_name_input: LineEdit = $LeftConfigPanel/VBoxContainer/ModelNameInput
@onready var platform_dropdown: OptionButton = $LeftConfigPanel/VBoxContainer/PlatformDropdown
@onready var body_dropdown: OptionButton = $LeftConfigPanel/VBoxContainer/BodyStyleDropdown
@onready var engine_dropdown: OptionButton = $LeftConfigPanel/VBoxContainer/EngineDropdown
@onready var trim_dropdown: OptionButton = $LeftConfigPanel/VBoxContainer/TrimDropdown

# Right Specs & Compliance Panels
@onready var stats_grid: GridContainer = $RightSpecsPanel/VBoxContainer/StatsGrid
@onready var msrp_slider: HSlider = $RightSpecsPanel/VBoxContainer/TargetMSRPSlider
@onready var rule_status_label: RichTextLabel = $RightCompliancePanel/VBoxContainer/RuleStatusLabel
@onready var check_standard: CheckBox = $RightCompliancePanel/VBoxContainer/CheckStandardPitch
@onready var check_loophole: CheckBox = $RightCompliancePanel/VBoxContainer/CheckLoopholePitch
@onready var approval_stamp: TextureRect = $RightCompliancePanel/VBoxContainer/ApprovalStamp

@onready var btn_cancel: Button = $BottomActionBar/BtnCancel
@onready var btn_pitch: Button = $BottomActionBar/BtnPitchCar

var _unlocked_engines: Array[Dictionary] = []
var _unlocked_bodies: Array[Dictionary] = []
var _stat_labels: Dictionary = {}

func _ready() -> void:
	btn_close.pressed.connect(func(): visible = false)
	btn_cancel.pressed.connect(func(): visible = false)
	btn_pitch.pressed.connect(_on_pitch_submitted)

	# Group compliance checkboxes
	var pitch_group := ButtonGroup.new()
	check_standard.button_group = pitch_group
	check_loophole.button_group = pitch_group
	check_standard.button_pressed = true

	# Refresh unlocked parts every time the studio is opened
	visibility_changed.connect(func(): if visible: refresh_available_parts())

	# Recalculate whenever any option or slider changes
	platform_dropdown.item_selected.connect(func(_i): recalculate_car())
	body_dropdown.item_selected.connect(func(_i): recalculate_car())
	engine_dropdown.item_selected.connect(func(_i): recalculate_car())
	trim_dropdown.item_selected.connect(func(_i): recalculate_car())
	msrp_slider.value_changed.connect(func(_v): recalculate_car())
	check_standard.toggled.connect(func(_on): recalculate_car())
	check_loophole.toggled.connect(func(_on): recalculate_car())

	_setup_static_dropdowns()
	_setup_stats_grid()
	refresh_available_parts()

func _setup_static_dropdowns() -> void:
	platform_dropdown.clear()
	platform_dropdown.add_item("Midsize A-Body (Tempest / LeMans)", 0)
	platform_dropdown.add_item("Pony F-Body (Firebird)", 1)
	platform_dropdown.add_item("Full-Size B-Body (Bonneville / Catalina)", 2)

	body_dropdown.clear()
	body_dropdown.add_item("2-Door Hardtop Coupe", 0)
	body_dropdown.add_item("2-Door Convertible", 1)
	body_dropdown.add_item("4-Door Sedan", 2)

	msrp_slider.min_value = 2100
	msrp_slider.max_value = 4800
	msrp_slider.step = 50
	msrp_slider.value = 2950

func _setup_stats_grid() -> void:
	for key in ["Unit Cost", "Target MSRP", "Profit Margin", "Horsepower", "Style Rating", "Est. MPG"]:
		var lbl := Label.new()
		lbl.text = "%s: --" % key
		stats_grid.add_child(lbl)
		_stat_labels[key] = lbl

func _extract_displacement_ci(eng: Dictionary) -> int:
	var ci: int = int(eng.get("displacement_ci", 0))
	if ci > 0:
		return ci
	var eng_name: String = str(eng.get("name", ""))
	var rx := RegEx.new()
	rx.compile("\\b(\\d{3})\\s*ci\\b")
	var m := rx.search(eng_name)
	if m:
		return int(m.get_string(1))
	return 326

func _extract_gm_penalty(eng: Dictionary) -> int:
	if eng.has("gm_favor_delta"):
		return absi(int(eng["gm_favor_delta"]))
	if eng.has("gm_risk"):
		return absi(int(eng["gm_risk"]))
	return 8

func refresh_available_parts() -> void:
	# Pull all unlocked engines from GameData CSV state
	_unlocked_engines = GameData.get_unlocked_by_category("Engine")

	# Provide a baseline 1957 engine if no R&D engines are unlocked yet
	if _unlocked_engines.is_empty():
		_unlocked_engines.append({
			"tech_id": "ENG_BASE_1957",
			"name": "347ci Strato-Streak V8 (Base)",
			"hp_bonus": 227,
			"style_bonus": 0,
			"mpg_bonus": 0,
			"cost_monthly": 25000,
			"gm_favor_delta": 0
		})

	engine_dropdown.clear()
	for i in range(_unlocked_engines.size()):
		var eng: Dictionary = _unlocked_engines[i]
		engine_dropdown.add_item("%s (%d HP)" % [
			str(eng.get("name", "Unknown Engine")),
			int(eng.get("hp_bonus", 200))
		], i)

	# Pull all unlocked body/trim options from GameData CSV state
	_unlocked_bodies = GameData.get_unlocked_by_category("Body")
	trim_dropdown.clear()
	trim_dropdown.add_item("Standard Chrome Trim", 0)
	for i in range(_unlocked_bodies.size()):
		trim_dropdown.add_item(str(_unlocked_bodies[i].get("name", "Custom Trim")), i + 1)

	recalculate_car()

func recalculate_car() -> void:
	if _unlocked_engines.is_empty():
		return

	var eng_idx: int = clampi(engine_dropdown.selected, 0, _unlocked_engines.size() - 1)
	var eng: Dictionary = _unlocked_engines[eng_idx]
	var platform_idx: int = maxi(0, platform_dropdown.selected)

	# Base platform stats (Explicitly typed as int)
	var base_cost: int = [1450, 1520, 1850][platform_idx]
	var base_style: int = [55, 72, 60][platform_idx]
	var base_mpg: int = [18, 17, 14][platform_idx]

	# Add selected trim bonus if an unlocked body tech is selected
	var trim_style: int = 0
	var trim_cost: int = 0
	if trim_dropdown.selected > 0 and (trim_dropdown.selected - 1) < _unlocked_bodies.size():
		var body_tech: Dictionary = _unlocked_bodies[trim_dropdown.selected - 1]
		trim_style = int(body_tech.get("style_bonus", 0))
		trim_cost = 120

	# Final Totals (safe .get() lookups for updated CSV headers)
	var monthly_dev_cost: float = float(eng.get("cost_monthly", 25000))
	var unit_cost: int = base_cost + int(monthly_dev_cost / 250.0) + trim_cost
	var target_msrp: int = int(msrp_slider.value)
	var margin: int = target_msrp - unit_cost
	var total_hp: int = int(eng.get("hp_bonus", 200))
	var eng_style: int = int(eng.get("style_bonus", 0))
	var eng_mpg: int = int(eng.get("mpg_bonus", eng.get("mpg_delta", 0)))

	var total_style: int = clampi(base_style + eng_style + trim_style, 10, 100)
	var total_mpg: int = maxi(8, base_mpg + eng_mpg)

	# Update UI Grid
	_stat_labels["Unit Cost"].text = "Unit Cost: $%d" % unit_cost
	_stat_labels["Target MSRP"].text = "Target MSRP: $%d" % target_msrp
	_stat_labels["Profit Margin"].text = "Margin: +$%d/car" % margin
	_stat_labels["Horsepower"].text = "Horsepower: %d HP" % total_hp
	_stat_labels["Style Rating"].text = "Style Rating: %d/100" % total_style
	_stat_labels["Est. MPG"].text = "Est. MPG: %d MPG" % total_mpg

	# GM Corporate 330ci Midsize Rule Check (A-Body = index 0)
	var ci: int = _extract_displacement_ci(eng)
	var gm_penalty: int = _extract_gm_penalty(eng)
	var violates_rule: bool = (platform_idx == 0 and ci > 330)

	if not violates_rule:
		rule_status_label.text = "[color=lime]COMPLIANT:[/color] Vehicle meets all GM Corporate Division guidelines."
		btn_pitch.disabled = false
	elif check_loophole.button_pressed:
		rule_status_label.text = "[color=yellow]LOOPHOLE ACTIVE:[/color] %dci exceeds 330ci limit. Pitching as 'Option Package' bypasses ban (-%d%% GM Favor)." % [ci, gm_penalty]
		btn_pitch.disabled = false
	else:
		rule_status_label.text = "[color=red]BLOCKED BY GM BOARD:[/color] %dci engine exceeds 330ci limit for Midsize A-Body! Select Option Package Loophole to bypass." % ci
		btn_pitch.disabled = true

func _on_pitch_submitted() -> void:
	var car_name := model_name_input.text.strip_edges()
	if car_name == "":
		car_name = "Pontiac Prototype"

	# Apply GM Corporate Favor penalty if pitched via the Option Package Loophole
	if not _unlocked_engines.is_empty() and check_loophole.button_pressed:
		var eng_idx: int = clampi(engine_dropdown.selected, 0, _unlocked_engines.size() - 1)
		var eng: Dictionary = _unlocked_engines[eng_idx]
		var ci: int = _extract_displacement_ci(eng)
		if platform_dropdown.selected == 0 and ci > 330 and has_node("/root/EconomyManager"):
			var penalty: int = _extract_gm_penalty(eng)
			EconomyManager.gm_favor = clampi(EconomyManager.gm_favor - penalty, 0, 100)
			EconomyManager.stats_updated.emit()

	print("PITCHED TO PRODUCTION: ", car_name)
	approval_stamp.visible = true
