extends Control

const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd");


"""
Quiz states:
	0: non started
	1: started, card 1 displayed
	2: started, card 2 displayed
	3: started, result buttons displayed
"""
var current_quiz_state: int = 0;
var _current_element_is_new: bool = false;


@onready var _difficulty_label: Label = %DifficultyLabel;


func _ready() -> void:
	%Card1.pressed.connect(next_stage_quiz);
	%Card2.pressed.connect(next_stage_quiz);
	update_display();


#
func init_quiz_turn() -> bool:
	if not Lib.start_quiz_turn():
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_result.tscn");
		return false;
	current_quiz_state = 1;
	return true;

#
func next_stage_quiz() -> void:
	#
	if current_quiz_state == 0:
		if not init_quiz_turn():
			return;
		init_quiz_display();
	elif current_quiz_state == 1:
		current_quiz_state = 2;
	elif current_quiz_state == 2:
		current_quiz_state = 3;
	elif current_quiz_state == 3:
		if not init_quiz_turn():
			return;
		init_quiz_display();
	#
	if not is_inside_tree():
		return;
	update_display();

#
func init_quiz_display() -> void:
	#
	Global.current_quiz_question_start_ms = Time.get_ticks_msec();
	#
	var element: Dictionary = Global.quiz_all_elements[Global.current_quiz_element];
	var words_src: Array = element[Global.current_lang_src];
	var words_dst: Array = element[Global.current_lang_dst];
	var txt_src: String = "; ".join(PackedStringArray(words_src));
	var txt_dst: String = "; ".join(PackedStringArray(words_dst));
	#
	if Global.current_quiz_question_sens == Global.QUIZ_SENS_SRC_DST:
		%Card1.set_text_content(txt_src, Global.current_lang_src);
		%Card2.set_text_content(txt_dst, Global.current_lang_dst);
	else:
		%Card2.set_text_content(txt_src, Global.current_lang_src);
		%Card1.set_text_content(txt_dst, Global.current_lang_dst);
	_current_element_is_new = QuizLib.is_element_first_time(
		Global.current_quiz_element
	);

#
func update_display() -> void:
	#
	%Quiz_State_0.visible = false;
	%Quiz_State_1.visible = false;
	%Quiz_State_2.visible = false;
	%Result.visible = false;
	#
	if current_quiz_state == 0:
		%Quiz_State_0.visible = true;
	elif current_quiz_state == 1:
		%Quiz_State_1.visible = true;
	elif current_quiz_state == 2:
		%Quiz_State_2.visible = true;
	elif current_quiz_state == 3:
		%Result.visible = true;
	#
	_update_first_time_notice();
	_update_quiz_status();
	_update_difficulty_label();
	_focus_active_control();


func _update_first_time_notice() -> void:
	if %FirstTimeLabel == null:
		return;
	%FirstTimeLabel.text = tr(
		"New word: it is normal not to know it yet. Take your time and focus on the answer to learn it."
	);
	%FirstTimeLabel.visible = current_quiz_state == 1 and _current_element_is_new;


func _update_difficulty_label() -> void:
	if _difficulty_label == null:
		return;
	if current_quiz_state == 0 or Global.current_quiz_element.is_empty():
		_difficulty_label.visible = false;
		return;
	var element: Variant = Global.quiz_all_elements.get(Global.current_quiz_element, {});
	if typeof(element) != TYPE_DICTIONARY:
		_difficulty_label.visible = false;
		return;
	var difficulty: int = AssessmentLibScript.get_element_difficulty(element as Dictionary);
	_difficulty_label.visible = true;
	if difficulty >= 0:
		_difficulty_label.text = tr("Question difficulty: %d") % difficulty;
	else:
		_difficulty_label.text = tr("Question difficulty: unknown");


func _focus_active_control() -> void:
	if not is_inside_tree():
		return;
	if current_quiz_state == 0:
		%Bt_start_quiz.grab_focus();
	elif current_quiz_state == 1:
		%Card1.grab_focus();
	elif current_quiz_state == 2:
		%Card2.grab_focus();
	elif current_quiz_state == 3:
		%Bt_0.grab_focus();

#
func _update_quiz_status() -> void:
	%QuizStatusLabel.visible = current_quiz_state > 0;
	%QuizStatusLabel.text = Lib.format_quiz_status(
		Lib.get_status_snapshot()
	);

#
func _on_bt_stop_quiz_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_result.tscn");

#
func _on_bt_0_pressed() -> void:
	Lib.submit_quiz_answer(0.0, "cards");
	next_stage_quiz();

#
func _on_bt_5_pressed() -> void:
	Lib.submit_quiz_answer(0.5, "cards");
	next_stage_quiz();

#
func _on_bt_10_pressed() -> void:
	Lib.submit_quiz_answer(1.0, "cards");
	next_stage_quiz();

#
func _on_bt_start_quiz_pressed() -> void:
	#
	Lib.init_quiz_variables();
	#
	next_stage_quiz();


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled();
		_on_bt_stop_quiz_pressed();


func _exit_tree() -> void:
	Tracking.flush();
