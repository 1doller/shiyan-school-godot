class_name CharCreate
extends Control
## 开局捏人界面：标题 → 输名字 → 选性别 → 选狗品种 → 进入校园关卡。
## UI 全部由本脚本在 _ready() 中构建，tscn 只提供根 Control 节点。

## 自测开关（编辑器里勾选后运行）：第 20 帧截图 → 模拟填表并确认 →
## 切关卡后第 40 帧再截图 → 退出。测完记得关回 false。
@export var self_test: bool = false
## 自测附属开关：只截开场图就退出，不模拟确认（用于验证小窗口布局）。
@export var self_test_exit_after_shot: bool = false

const LEVEL_CAMPUS: String = "res://scenes/levels/level_campus.tscn"
const MAX_NAME_LENGTH: int = 8

const BREED_DEFS: Array[Dictionary] = [
	{
		"id": &"dahuang",
		"name": "大黄",
		"desc": "均衡 · 跑得快的野狗",
		"img": "res://assets/ui/breed_previews/dahuang.png",
	},
	{
		"id": &"beagle",
		"name": "比格",
		"desc": "侦查 · 鼻子最灵",
		"img": "res://assets/ui/breed_previews/beagle.png",
	},
	{
		"id": &"teddy",
		"name": "泰迪",
		"desc": "讨食 · 学生最爱",
		"img": "res://assets/ui/breed_previews/teddy.png",
	},
	{
		"id": &"golden",
		"name": "金毛",
		"desc": "家人线 · 爸妈更容易认出你",
		"img": "res://assets/ui/breed_previews/golden.png",
	},
]

# 配色（深色简洁风）
const COLOR_BG := Color(0.10, 0.11, 0.14)
const COLOR_CARD := Color(0.16, 0.18, 0.23)
const COLOR_CARD_SELECTED := Color(0.20, 0.23, 0.31)
const COLOR_ACCENT := Color(1.0, 0.82, 0.40)
const COLOR_TEXT := Color(0.92, 0.92, 0.95)
const COLOR_TEXT_DIM := Color(0.62, 0.65, 0.72)

var _name_edit: LineEdit
var _confirm_button: Button
var _gender_group: ButtonGroup
var _breed_cards: Dictionary = {}  # StringName -> PanelContainer

var _selected_gender: StringName = &"male"
var _selected_breed: StringName = &"dahuang"

# 自测状态
var _test_frame: int = 0
var _test_shot_done: bool = false
const TEST_DIR: String = "C:/Users/adoller/Documents/kimi/tasks/2026-09-13/12-14-29-739d17ae"


func _ready() -> void:
	_build_ui()
	_refresh_breed_cards()
	_validate()
	set_process(self_test)


# ---------------------------------------------------------------- UI 构建

func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var bg := ColorRect.new()
	bg.color = COLOR_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 48)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)

	# 外层三段式：标题（固定顶部）→ 表单（可滚动）→ 确认按钮（钉死底部）。
	# 这样不管窗口多矮（编辑器内嵌视图、矮手机屏），按钮永远在屏幕上。
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 14)
	margin.add_child(outer)

	# 标题
	var title := Label.new()
	title.text = "屎淹学校3 · 非礼勿食"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", COLOR_TEXT)
	outer.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "—— 开学第一天，先认识一下你自己 ——"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", COLOR_TEXT_DIM)
	outer.add_child(subtitle)

	# 可滚动表单区
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox)

	# 名字
	vbox.add_child(_make_section_label("你的名字"))
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "写下你的名字…"
	_name_edit.max_length = MAX_NAME_LENGTH
	_name_edit.custom_minimum_size = Vector2(0, 64)
	_name_edit.add_theme_font_size_override("font_size", 28)
	_name_edit.text_changed.connect(_on_name_changed)
	vbox.add_child(_name_edit)

	vbox.add_child(_make_spacer(4))

	# 性别
	vbox.add_child(_make_section_label("性别"))
	_gender_group = ButtonGroup.new()
	var gender_row := HBoxContainer.new()
	gender_row.add_theme_constant_override("separation", 16)
	vbox.add_child(gender_row)
	for g: Dictionary in [
		{"id": &"male", "name": "男生"},
		{"id": &"female", "name": "女生"},
	]:
		var btn := Button.new()
		btn.text = g["name"]
		btn.toggle_mode = true
		btn.button_group = _gender_group
		btn.custom_minimum_size = Vector2(0, 60)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 26)
		var gender_id: StringName = g["id"]
		btn.toggled.connect(func(pressed: bool) -> void:
			if pressed:
				_selected_gender = gender_id
		)
		gender_row.add_child(btn)
		if gender_id == &"male":
			btn.button_pressed = true  # 默认男生

	vbox.add_child(_make_spacer(4))

	# 品种
	vbox.add_child(_make_section_label("选择你的狗"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(grid)
	for breed_def: Dictionary in BREED_DEFS:
		grid.add_child(_make_breed_card(breed_def))

	vbox.add_child(_make_spacer(6))

	# 确认按钮（钉在外层底部，不随表单滚动，永远可见）
	_confirm_button = Button.new()
	_confirm_button.text = "开始这一天"
	_confirm_button.custom_minimum_size = Vector2(0, 76)
	_confirm_button.add_theme_font_size_override("font_size", 32)
	_confirm_button.pressed.connect(_on_confirm_pressed)
	outer.add_child(_confirm_button)


func _make_section_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 22)
	label.add_theme_color_override("font_color", COLOR_TEXT_DIM)
	return label


func _make_spacer(height: int) -> Control:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, height)
	return spacer


func _make_breed_card(breed_def: Dictionary) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var breed_id: StringName = breed_def["id"]

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 4)
	card.add_child(vbox)

	var tex := TextureRect.new()
	tex.texture = load(breed_def["img"]) as Texture2D
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex.custom_minimum_size = Vector2(180, 180)
	tex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(tex)

	var name_label := Label.new()
	name_label.text = breed_def["name"]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 28)
	name_label.add_theme_color_override("font_color", COLOR_TEXT)
	vbox.add_child(name_label)

	var desc_label := Label.new()
	desc_label.text = breed_def["desc"]
	desc_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_label.add_theme_font_size_override("font_size", 16)
	desc_label.add_theme_color_override("font_color", COLOR_TEXT_DIM)
	vbox.add_child(desc_label)

	card.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				_select_breed(breed_id)
	)

	_breed_cards[breed_id] = card
	return card


func _card_style(selected: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_CARD_SELECTED if selected else COLOR_CARD
	style.set_corner_radius_all(16)
	style.set_border_width_all(4 if selected else 2)
	style.border_color = COLOR_ACCENT if selected else Color(0.28, 0.30, 0.36)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style


func _refresh_breed_cards() -> void:
	for breed_id: StringName in _breed_cards.keys():
		var card: PanelContainer = _breed_cards[breed_id]
		card.add_theme_stylebox_override("panel", _card_style(breed_id == _selected_breed))


func _select_breed(breed_id: StringName) -> void:
	_selected_breed = breed_id
	_refresh_breed_cards()


# ---------------------------------------------------------------- 交互逻辑

func _on_name_changed(_new_text: String) -> void:
	_validate()


func _validate() -> void:
	_confirm_button.disabled = _name_edit.text.strip_edges().is_empty()


func _on_confirm_pressed() -> void:
	GameState.player_name = _name_edit.text.strip_edges()
	GameState.breed = _selected_breed
	GameState.gender = _selected_gender
	print("[CharCreate] 确认: 名字=%s 品种=%s(%s) 性别=%s(%s)" % [
		GameState.player_name,
		GameState.breed, GameState.breed_display_name(),
		GameState.gender, GameState.gender_display_name(),
	])
	# 注：模板 SceneManager.swap_scenes 带加载屏渐隐动画，帧数截图不确定，
	# 这里直接用 change_scene_to_file 切换（GameState 是 autoload，无需数据交接）。
	get_tree().change_scene_to_file(LEVEL_CAMPUS)


# ---------------------------------------------------------------- 自测

func _process(_delta: float) -> void:
	if not self_test or _test_shot_done:
		return
	_test_frame += 1
	if _test_frame == 20:
		var img := get_viewport().get_texture().get_image()
		img.save_png(TEST_DIR + "/screenshot_charcreate.png")
		print("[CharCreateTest] 截图1已保存: screenshot_charcreate.png")
		_test_shot_done = true
		if self_test_exit_after_shot:
			get_tree().quit()
		else:
			_run_simulated_confirm()


## 程序内模拟：填名字、选泰迪、选女生，然后走确认按钮的处理函数
func _run_simulated_confirm() -> void:
	_name_edit.text = "阿伟"
	_validate()
	_select_breed(&"teddy")
	_selected_gender = &"female"
	# 切场景后本节点会立刻脱离 SceneTree，lambda 也会随之失效，
	# 所以数帧/截图2交给独立的 watcher 节点（挂在 root 上，换场景后存活）
	var watcher_script := load("res://scenes/menus/char_create_test_watcher.gd") as GDScript
	var watcher := watcher_script.new() as Node
	watcher.set("shot_path", TEST_DIR + "/screenshot_after_create.png")
	get_tree().root.add_child(watcher)
	_on_confirm_pressed()
