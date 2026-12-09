extends Control

const UI_LOCALES: Array[String] = [
	"en",
	"fr",
	"de",
	"es",
	"jp",
	"cn",
	"kr"
];

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_opt_ui_locale_item_selected(index: int) -> void:
	if index < 0 or index >= UI_LOCALES.size():
		return;
	Global.set_ui_locale(UI_LOCALES[index]);
	get_tree().reload_current_scene();
