extends Control

# Multiplicateur de la taille de l'arène par rapport à l'écran.
# 2.0 = arène deux fois plus grande que l'écran dans chaque direction.
const ARENA_SIZE: float = 1.0

const TEXTS: Array[String] = [
	"Bienvenue !",
	"Bonjour",
	"Welcome!",
	"Hello",
	"Willkommen!",
	"Hallo",
	"¡Bienvenido!",
	"Hola",
	"欢迎！",
	"你好",
	"ようこそ！",
	"こんにちは",
	"환영합니다!",
	"안녕하세요",
];

const FAR_FONT_MIN: int = 48;
const FAR_FONT_MAX: int = 72;
const NEAR_FONT_MIN: int = 28;
const NEAR_FONT_MAX: int = 44;
const FAR_ALPHA_MIN: float = 0.02;
const FAR_ALPHA_MAX: float = 0.04;
const NEAR_ALPHA_MIN: float = 0.06;
const NEAR_ALPHA_MAX: float = 0.08;
const FAR_SPEED_MIN: float = 10.0;
const FAR_SPEED_MAX: float = 18.0;
const NEAR_SPEED_MIN: float = 18.0;
const NEAR_SPEED_MAX: float = 30.0;

var _field: Control;
var _field_size: Vector2 = Vector2.ZERO;
var _labels: Array[Dictionary] = [];


func _ready() -> void:
	_field = Control.new();
	_field.mouse_filter = Control.MOUSE_FILTER_IGNORE;
	add_child(_field);
	_update_field_bounds();
	_spawn_labels();
	get_viewport().size_changed.connect(_on_viewport_size_changed);


func _process(delta: float) -> void:

	for entry in _labels:

		var label: Label = entry["node"];
		var velocity: Vector2 = entry["velocity"]
		label.position += velocity * delta
		#
		if label.position.x <= 0.0 and velocity.x < 0.0:
			label.position.x = 0.0
			velocity.x = -velocity.x
		elif label.position.x + label.size.x >= _field_size.x and velocity.x > 0.0:
			label.position.x = _field_size.x - label.size.x
			velocity.x = -velocity.x
		#
		if label.position.y <= 0.0 and velocity.y < 0.0:
			label.position.y = 0.0
			velocity.y = -velocity.y
		elif label.position.y + label.size.y >= _field_size.y and velocity.y > 0.0:
			label.position.y = _field_size.y - label.size.y
			velocity.y = -velocity.y
		#
		entry["velocity"] = velocity


func _update_field_bounds() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	_field_size = viewport_size * ARENA_SIZE
	_field.size = _field_size
	_field.position = -(_field_size - viewport_size) / 2.0


func _on_viewport_size_changed() -> void:
	_update_field_bounds()
	for entry in _labels:
		var label: Label = entry["node"]
		label.position.x = clampf(label.position.x, 0.0, maxf(0.0, _field_size.x - label.size.x))
		label.position.y = clampf(label.position.y, 0.0, maxf(0.0, _field_size.y - label.size.y))


func _spawn_labels() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var visible_rect: Rect2 = Rect2((_field_size - viewport_size) / 2.0, viewport_size)
	var field_rect: Rect2 = Rect2(Vector2.ZERO, _field_size)
	#
	for i in TEXTS.size():
		var is_far: bool = i % 2 == 0
		var font_size: int
		var alpha: float
		var speed: float
		if is_far:
			font_size = randi_range(FAR_FONT_MIN, FAR_FONT_MAX)
			alpha = randf_range(FAR_ALPHA_MIN, FAR_ALPHA_MAX)
			speed = randf_range(FAR_SPEED_MIN, FAR_SPEED_MAX)
		else:
			font_size = randi_range(NEAR_FONT_MIN, NEAR_FONT_MAX)
			alpha = randf_range(NEAR_ALPHA_MIN, NEAR_ALPHA_MAX)
			speed = randf_range(NEAR_SPEED_MIN, NEAR_SPEED_MAX)
		#
		var angle: float = deg_to_rad(randf_range(20.0, 70.0))
		var direction: Vector2 = Vector2(cos(angle), sin(angle))
		if randf() < 0.5:
			direction.x = -direction.x
		if randf() < 0.5:
			direction.y = -direction.y
		#
		var label: Label = Label.new()
		label.text = TEXTS[i]
		label.add_theme_font_size_override("font_size", font_size)
		label.modulate = Color(1.0, 1.0, 1.0, alpha)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.z_index = randi_range(-8, -1)
		_field.add_child(label)
		label.size = label.get_minimum_size()
		#
		var rect: Rect2 = visible_rect if i < 4 else field_rect
		label.position = _random_position_in_rect(rect, label.size)
		_labels.append({"node": label, "velocity": direction * speed})


func _random_position_in_rect(rect: Rect2, label_size: Vector2) -> Vector2:
	var min_x: float = rect.position.x
	var max_x: float = maxf(rect.position.x, rect.end.x - label_size.x)
	var min_y: float = rect.position.y
	var max_y: float = maxf(rect.position.y, rect.end.y - label_size.y)
	return Vector2(randf_range(min_x, max_x), randf_range(min_y, max_y))
