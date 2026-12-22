extends CanvasLayer

const CAM_PATHS = [
	"res://assets/cams/canteen.png",
	"res://assets/cams/office.png",
	"res://assets/cams/library.png",
	"res://assets/cams/oblesquare.png",
	"res://assets/cams/hallway.png",
]

const CAM_ZONES = [
	{ "index": 0, "name": "Canteen", "rect": Rect2(0.243, 0.524, 0.073, 0.186) },
	{ "index": 1, "name": "Faculty / Office", "rect": Rect2(0.626, 0.568, 0.074, 0.194) },
	{ "index": 2, "name": "Library", "rect": Rect2(0.270, 0.188, 0.073, 0.192) },
	{ "index": 3, "name": "Oblation Square", "rect": Rect2(0.412, 0.205, 0.096, 0.157) },
	{ "index": 4, "name": "Hallway", "rect": Rect2(0.595, 0.005, 0.100, 0.160) },
]

const YOU_RECT = Rect2(0.435, 0.790, 0.072, 0.164)
const CLOSE_BTN_RECT = Rect2(0.02, 0.80, 0.21, 0.14)

var camera_manager = null
var power_manager = null
var night_manager = null
var camera_feed: TextureRect = null
var map_rect: TextureRect = null
var cam_switch_sfx: AudioStreamPlayer = null
var close_cam_btn: Button = null
var you_btn: Button = null

var cam_buttons = []
var last_cam_index: int = 0

var style_normal: StyleBoxFlat
var style_hover: StyleBoxFlat
var style_active: StyleBoxFlat


func _ready() -> void:
	var root = get_parent()
	if root != null:
		camera_manager = root.get_node_or_null("CameraManager")
		power_manager = root.get_node_or_null("PowerManager")
		night_manager = root.get_node_or_null("NightManager")
		camera_feed = root.get_node_or_null("CameraSystem/CameraFeed") as TextureRect

	map_rect = get_node_or_null("Map") as TextureRect
	if map_rect == null:
		push_error("MapLayer: Map TextureRect child not found!")
		return

	cam_switch_sfx = AudioStreamPlayer.new()
	cam_switch_sfx.bus = &"SFX"
	var switch_stream = ResourceLoader.load("res://assets/Gameplay music & suffix/cam_switch.mp3") as AudioStream
	if switch_stream != null:
		cam_switch_sfx.stream = switch_stream
	add_child(cam_switch_sfx)

	_init_styles()
	_build_hotspot_buttons()
	_build_you_button()
	_build_close_button()

	map_rect.resized.connect(_layout_buttons)
	_layout_buttons()
	print("MapLayer ready: ", cam_buttons.size(), " camera buttons created")


func _init_styles() -> void:
	style_normal = StyleBoxFlat.new()
	style_normal.bg_color = Color(1.0, 1.0, 1.0, 0.06)
	style_normal.border_color = Color(0.9, 0.9, 0.9, 0.65)
	style_normal.set_border_width_all(2)

	style_hover = StyleBoxFlat.new()
	style_hover.bg_color = Color(1.0, 1.0, 1.0, 0.28)
	style_hover.border_color = Color(1.0, 1.0, 1.0, 0.95)
	style_hover.set_border_width_all(2)

	style_active = StyleBoxFlat.new()
	style_active.bg_color = Color(0.2, 0.95, 0.35, 0.38)
	style_active.border_color = Color(0.35, 1.0, 0.45, 0.95)
	style_active.set_border_width_all(3)


func _build_hotspot_buttons() -> void:
	for zone in CAM_ZONES:
		var idx: int = zone["index"]
		var rect: Rect2 = zone["rect"]

		var btn: Button = Button.new()
		btn.tooltip_text = zone["name"]
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_stylebox_override("normal", style_normal)
		btn.add_theme_stylebox_override("hover", style_hover)
		btn.add_theme_stylebox_override("pressed", style_active)
		btn.pressed.connect(_on_cam_button_pressed.bind(idx))

		map_rect.add_child(btn)
		cam_buttons.append({ "index": idx, "rect": rect, "button": btn })


func _build_you_button() -> void:
	you_btn = Button.new()
	you_btn.tooltip_text = "Return to Office"
	you_btn.visible = false
	you_btn.focus_mode = Control.FOCUS_NONE
	you_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var you_normal: StyleBoxFlat = StyleBoxFlat.new()
	you_normal.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	you_normal.border_color = Color(1.0, 1.0, 1.0, 0.35)
	you_normal.set_border_width_all(1)

	you_btn.add_theme_stylebox_override("normal", you_normal)
	you_btn.add_theme_stylebox_override("hover", style_hover)
	you_btn.add_theme_stylebox_override("pressed", style_hover)
	you_btn.pressed.connect(_on_close_cam_pressed)
	map_rect.add_child(you_btn)


func _build_close_button() -> void:
	close_cam_btn = Button.new()
	close_cam_btn.text = "Close Cam"
	close_cam_btn.visible = false
	close_cam_btn.focus_mode = Control.FOCUS_NONE
	close_cam_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_cam_btn.pressed.connect(_on_close_cam_pressed)
	map_rect.add_child(close_cam_btn)


func _layout_buttons() -> void:
	if map_rect == null:
		return
	var map_size: Vector2 = map_rect.size
	if map_size == Vector2.ZERO:
		map_size = Vector2(720.0, 405.0)

	for entry in cam_buttons:
		var btn: Button = entry["button"]
		var rect: Rect2 = entry["rect"]
		btn.position = Vector2(rect.position.x * map_size.x, rect.position.y * map_size.y)
		btn.size = Vector2(rect.size.x * map_size.x, rect.size.y * map_size.y)

	if you_btn != null:
		you_btn.position = Vector2(YOU_RECT.position.x * map_size.x, YOU_RECT.position.y * map_size.y)
		you_btn.size = Vector2(YOU_RECT.size.x * map_size.x, YOU_RECT.size.y * map_size.y)

	if close_cam_btn != null:
		close_cam_btn.position = Vector2(CLOSE_BTN_RECT.position.x * map_size.x, CLOSE_BTN_RECT.position.y * map_size.y)
		close_cam_btn.size = Vector2(CLOSE_BTN_RECT.size.x * map_size.x, CLOSE_BTN_RECT.size.y * map_size.y)


func _get_current_cam_index() -> int:
	if camera_feed != null and camera_feed.texture != null:
		var path: String = camera_feed.texture.resource_path
		var found: int = CAM_PATHS.find(path)
		if found != -1:
			last_cam_index = found
			return found
	return last_cam_index


func _play_switch_sfx() -> void:
	if cam_switch_sfx != null and cam_switch_sfx.stream != null:
		cam_switch_sfx.play()


func _on_cam_button_pressed(cam_index: int) -> void:
	if camera_manager == null:
		return
	if power_manager != null and power_manager.is_power_out():
		return

	if camera_manager.is_open() and _get_current_cam_index() == cam_index:
		camera_manager.close_cameras()
	else:
		last_cam_index = cam_index
		camera_manager.switch_camera(cam_index)
		if not camera_manager.is_open():
			camera_manager.open_cameras()

	_play_switch_sfx()


func _on_close_cam_pressed() -> void:
	if camera_manager != null and camera_manager.is_open():
		camera_manager.close_cameras()
		_play_switch_sfx()


func _process(_delta: float) -> void:
	if map_rect == null:
		return

	var should_show: bool = true
	if power_manager != null and power_manager.is_power_out():
		should_show = false
	elif night_manager != null and (night_manager.is_any_game_over() or night_manager.is_game_won()):
		should_show = false

	map_rect.visible = should_show
	if not should_show:
		return

	var cam_open: bool = camera_manager != null and bool(camera_manager.is_open())
	var active_cam: int = _get_current_cam_index()

	if close_cam_btn != null:
		close_cam_btn.visible = cam_open
	if you_btn != null:
		you_btn.visible = cam_open

	for entry in cam_buttons:
		var btn: Button = entry["button"]
		var btn_index: int = entry["index"]
		if cam_open and btn_index == active_cam:
			btn.add_theme_stylebox_override("normal", style_active)
		else:
			btn.add_theme_stylebox_override("normal", style_normal)
