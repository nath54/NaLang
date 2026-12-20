class_name UiLib
extends RefCounted

# Small UI helpers shared by scrollable pages.


static func configure_scroll_touch(scroll: ScrollContainer) -> void:
	if scroll == null:
		return;
	for child in scroll.get_children():
		UiLib._set_decorative_mouse_filter(child);


static func _set_decorative_mouse_filter(node: Node) -> void:
	if node is Control:
		var control: Control = node;
		if not (
			control is BaseButton
			or control is LineEdit
			or control is TextEdit
			or control is Slider
			or control is SpinBox
		):
			control.mouse_filter = Control.MOUSE_FILTER_IGNORE;
	for child in node.get_children():
		UiLib._set_decorative_mouse_filter(child);
