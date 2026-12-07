# MainHUDController.gd
# Attach to: MainGame/UI_Canvas (CanvasLayer)
extends CanvasLayer

# --- Top Ticker Bar Nodes ---
@onready var date_label: Label = $TopTickerBar.find_child("DateLabel", true, false)
@onready var btn_pause: Button = $TopTickerBar.find_child("BtnPause", true, false)
@onready var btn_1x: Button = $TopTickerBar.find_child("Btn1x", true, false)
@onready var btn_2x: Button = $TopTickerBar.find_child("Btn2x", true, false)
@onready var btn_3x: Button = $TopTickerBar.find_child("Btn3x", true, false)
@onready var finance_ticker: RichTextLabel = $TopTickerBar.find_child("FinanceTicker", true, false)
@onready var telemetry_ticker: RichTextLabel = $TopTickerBar.find_child("TelemetryTicker", true, false)

# --- Bottom Breaking News Bar Nodes ---
@onready var news_clip: Control = $BottomNewsBar.find_child("NewsClipContainer", true, false)
@onready var news_label: Label = $BottomNewsBar.find_child("NewsScrollLabel", true, false)

# --- Left Sidebar Nodes ---
@onready var main_dropdown: OptionButton = $LeftSidebar/MainDropdown
@onready var btn_build_f: Button = $LeftSidebar/BuildPanel/VBoxContainer/BtnBuildF
@onready var btn_build_d: Button = $LeftSidebar/BuildPanel/VBoxContainer/BtnBuildD
@onready var btn_build_c: Button = $LeftSidebar/BuildPanel/VBoxContainer/BtnBuildC

# --- Instantiated Studio Overlays & World Map Layer ---
@onready var rd_studio: Control = $RD_Studio
@onready var pitch_studio: Control = $Pitch_Studio
@onready var buildings_layer: Node2D = $"../WorldMap/BuildingsLayer"

const NEWS_SCROLL_SPEED: float = 95.0

func _ready() -> void:
	# Keep HUD responsive even if the scene tree is paused
	process_mode = Node.PROCESS_MODE_ALWAYS

	# Prevent buttons from staying highlighted with a focus box after clicking
	for node in find_children("*", "Button", true, false):
		node.focus_mode = Control.FOCUS_NONE

	# Ensure BBCode is forced ON in code as well as the Inspector
	if finance_ticker:
		finance_ticker.bbcode_enabled = true
	if telemetry_ticker:
		telemetry_ticker.bbcode_enabled = true

	# Configure Breaking News Marquee Label (wrap in a plain Control so Containers don't lock position.x)
	if news_label:
		if news_clip == null or news_clip is Container:
			var host: Control = news_clip if news_clip != null else $BottomNewsBar
			var plain_clip := Control.new()
			plain_clip.name = "RuntimeNewsClip"
			plain_clip.clip_contents = true
			plain_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			plain_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
			plain_clip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			host.add_child(plain_clip)
			news_label.reparent(plain_clip)
			news_clip = plain_clip

		news_clip.clip_contents = true
		news_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
		news_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		news_label.text = "1957 AUTOMOTIVE OUTLOOK: BUNKIE KNUDSEN TAKES COMMAND AT PONTIAC MOTOR DIVISION — DETROIT EYES NEW PERFORMANCE ERA..."
		news_label.reset_size()
		var start_x: float = news_clip.size.x if news_clip.size.x > 10.0 else 800.0
		var start_y: float = maxf(0.0, (news_clip.size.y - news_label.size.y) * 0.5)
		news_label.position = Vector2(start_x, start_y)
	else:
		push_warning("[MainHUD] NewsScrollLabel not found under BottomNewsBar!")

	# Start with studio overlays hidden
	if rd_studio:
		rd_studio.visible = false
	if pitch_studio:
		pitch_studio.visible = false

	_setup_department_dropdown()
	_connect_signals()
	_refresh_top_tickers()

	if has_node("/root/TimeManager") and date_label:
		date_label.text = TimeManager.get_formatted_date()

func _process(delta: float) -> void:
	# Smooth horizontal marquee scroll for Breaking News
	if news_label and news_clip:
		var clip_w: float = news_clip.size.x if news_clip.size.x > 10.0 else get_viewport().get_visible_rect().size.x
		var text_w: float = maxf(news_label.size.x, news_label.get_minimum_size().x)
		news_label.position.x -= NEWS_SCROLL_SPEED * delta
		news_label.position.y = maxf(0.0, (news_clip.size.y - news_label.size.y) * 0.5)
		if news_label.position.x + text_w < 0.0:
			news_label.position.x = clip_w

func _setup_department_dropdown() -> void:
	main_dropdown.clear()
	main_dropdown.add_item("Select Department...", 0)
	main_dropdown.add_item("1. Active Vehicle Lineup", 1)
	main_dropdown.add_item("2. Pitch & Design Studio", 2)
	main_dropdown.add_item("3. R&D Tech Tree", 3)
	main_dropdown.add_item("4. Real Estate & Plants", 4)
	main_dropdown.add_item("5. HR & Racing Agents", 5)
	main_dropdown.add_item("6. Media & Press Stunts", 6)
	main_dropdown.add_item("7. Historical Events Log", 7)
	main_dropdown.select(0)

func _connect_signals() -> void:
	# 1. Dropdown Navigation
	main_dropdown.item_selected.connect(_on_dropdown_selected)

	# 2. Time Speed Controls
	if has_node("/root/TimeManager"):
		TimeManager.day_ticked.connect(func(_d: int, _m: int, _y: int, date_str: String):
			if date_label:
				date_label.text = date_str
		)
		TimeManager.month_ticked.connect(_on_month_ticked)
		if btn_pause: btn_pause.pressed.connect(func(): TimeManager.set_speed(0))
		if btn_1x: btn_1x.pressed.connect(func(): TimeManager.set_speed(1))
		if btn_2x: btn_2x.pressed.connect(func(): TimeManager.set_speed(2))
		if btn_3x: btn_3x.pressed.connect(func(): TimeManager.set_speed(3))

	# 3. Economy & Ticker Updates
	if has_node("/root/EconomyManager"):
		EconomyManager.stats_updated.connect(_refresh_top_tickers)

	# 4. Real Estate Building Placement Buttons (F, D, C)
	if buildings_layer:
		if btn_build_f: btn_build_f.pressed.connect(func(): buildings_layer.set_build_mode("F"))
		if btn_build_d: btn_build_d.pressed.connect(func(): buildings_layer.set_build_mode("D"))
		if btn_build_c: btn_build_c.pressed.connect(func(): buildings_layer.set_build_mode("C"))

	# 5. Historical & Random Events -> Breaking News Ticker
	if has_node("/root/EventManager"):
		EventManager.event_triggered.connect(_on_news_headline_received)

	# 6. Enemy AI Car Launches -> Breaking News Ticker
	if has_node("/root/EnemyAIManager"):
		EnemyAIManager.ai_launched_car.connect(func(comp: String, car: String, hp: int):
			var msg := "RIVAL ALERT: %s UNVEILS NEW %s (%d HP) — DEALERSHIPS PREPARING LAUNCH..." % [comp.to_upper(), car.to_upper(), hp]
			_on_news_headline_received(msg, false)
		)

	# 7. Rival Conglomerate & Subsidiary News -> Breaking News Ticker
	if has_node("/root/RivalStudioManager"):
		RivalStudioManager.rival_news_posted.connect(_on_news_headline_received)

func _on_month_ticked(_year: int, _month: int, date_str: Variant = "") -> void:
	if date_label and str(date_str) != "":
		date_label.text = str(date_str)
	_refresh_top_tickers()

func _on_news_headline_received(headline: String, is_breaking: bool) -> void:
	print("[HUD News] ", headline)
	if news_label and news_clip:
		news_label.text = headline
		news_label.modulate = Color(1.0, 0.9, 0.35) if is_breaking else Color.WHITE
		news_label.reset_size()
		var clip_w: float = news_clip.size.x if news_clip.size.x > 10.0 else get_viewport().get_visible_rect().size.x
		news_label.position.x = clip_w
	_refresh_top_tickers()

func _on_dropdown_selected(index: int) -> void:
	var id := main_dropdown.get_item_id(index)

	# Hide open studio overlays before switching
	if rd_studio: rd_studio.visible = false
	if pitch_studio: pitch_studio.visible = false

	match id:
		1:
			print("Open Active Vehicle Lineup")
		2:
			if pitch_studio: pitch_studio.visible = true
		3:
			if rd_studio: rd_studio.visible = true
		4:
			print("Focus Real Estate Panel")
		5:
			print("Open HR & Racing Agents")
		6:
			print("Open Media & Press Stunts")
		7:
			print("Open Historical Events Log")

	# Reset dropdown back to "Select Department..." so the same option can be clicked again later
	main_dropdown.select(0)

# --- Top Ticker Formatting with ▲ / ▼ Trend Arrows ---

func _trend_arrow(current_val: float, prev_val: float, invert_good: bool = false) -> String:
	if is_equal_approx(current_val, prev_val):
		return "[color=#aaaaaa]•[/color]"
	var went_up := current_val > prev_val
	var is_good := (not went_up) if invert_good else went_up
	var arrow := "▲" if went_up else "▼"
	var col := "#55ff66" if is_good else "#ff5555"
	return "[color=%s]%s[/color]" % [col, arrow]

func _refresh_top_tickers() -> void:
	if not has_node("/root/EconomyManager"):
		return

	var e := EconomyManager

	# Left/Center Financial Ticker: Cash & Net Revenue
	if finance_ticker:
		var rev_sign := "+" if e.net_revenue >= 0 else "-"
		var rev_color := "#55ff66" if e.net_revenue >= 0 else "#ff5555"
		finance_ticker.text = (
			"[b]CASH:[/b] [color=#88ff88]$%.2fM[/color] %s   |   " +
			"[b]NET REV:[/b] [color=%s]%s$%dk/mo[/color] %s"
		) % [
			e.cash / 1000000.0, _trend_arrow(e.cash, e.prev_cash),
			rev_color, rev_sign, int(abs(e.net_revenue) / 1000.0), _trend_arrow(e.net_revenue, e.prev_revenue)
		]

	# Right Telemetry Ticker: Hype, GM Favor, Competition, Brand Loyalty
	if telemetry_ticker:
		telemetry_ticker.text = (
			"[b]HYPE:[/b] [color=#ffaa44]%d%%[/color] %s  |  " +
			"[b]GM FAVOR:[/b] [color=#ffee55]%d%%[/color] %s  |  " +
			"[b]COMPETITION:[/b] [color=#ff6666]%d%%[/color] %s  |  " +
			"[b]LOYALTY:[/b] [color=#66ccff]%d%%[/color] %s"
		) % [
			e.hype, _trend_arrow(e.hype, e.prev_hype),
			e.gm_favor, _trend_arrow(e.gm_favor, e.prev_gm_favor),
			e.competition, _trend_arrow(e.competition, e.prev_competition, true),
			e.brand_loyalty, _trend_arrow(e.brand_loyalty, e.prev_brand_loyalty)
		]
