extends Control

const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd");
const REPEAT_WRONG_THRESHOLD: float = 0.8;


"""
Quiz states:
	0: non started
	1: started, question with input displayed
	2: started, answer with score displayed
	3: repetition wait (memorize then forced wait)
	4: repetition input
	5: repetition answer score displayed
"""
var current_quiz_state: int = 0;

# Repeat flow timings (seconds). Kept as variables so tests can shorten them.
var repeat_memorize_seconds: float = 5.0;
var repeat_wait_seconds: float = 5.0;
var _repeat_phase: int = 0;
var _repeat_phase_elapsed: float = 0.0;
var _repeat_answer_input: String = "";
var _repeat_last_score: float = 0.0;
var _repeat_last_correct: bool = false;
var _current_element_is_new: bool = false;
var _last_answer_was_wrong: bool = false;

@onready var _title_label: Label = %Titre;
@onready var _difficulty_label: Label = %DifficultyLabel;


func _ready() -> void:
	%LineEdit.placeholder_text = tr("Your answer here");
	%LineEdit_Repeat.placeholder_text = tr("Your answer here");
	if Global.lesson_validation_active:
		_title_label.text = tr("Sheet validation: %s") % Global.lesson_validation_title;
	elif Global.quiz_is_level_assessment:
		_title_label.text = tr("Level assessment");
	update_display();
	if Global.lesson_validation_active or Global.quiz_is_level_assessment:
		_on_bt_start_quiz_pressed.call_deferred();

#
func init_quiz_turn() -> bool:
	if not Lib.start_quiz_turn():
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_result.tscn");
		return false;
	current_quiz_state = 1;
	return true;

#
func _advance_to_next_question() -> void:
	if not init_quiz_turn():
		return;
	init_quiz_display();

#
func next_stage_quiz() -> void:
	#
	if current_quiz_state == 0:
		if not init_quiz_turn():
			return;
		init_quiz_display();
	elif current_quiz_state == 1:
		_show_original_result();
	elif current_quiz_state == 2:
		_advance_to_next_question();
	elif current_quiz_state == 4:
		_show_repeat_result();
	elif current_quiz_state == 5:
		_advance_to_next_question();
	#
	if not is_inside_tree():
		return;
	update_display();

#
func _show_original_result() -> void:
	current_quiz_state = 2;
	#
	var user_input: String = %LineEdit.text;
	# Affichage de votre réponse
	%Label_Votre_Reponse.text = tr("Your answer was: %s") % [user_input];
	#
	var element: Dictionary = Global.quiz_all_elements[Global.current_quiz_element];
	var words_src: Array = element[Global.current_lang_src];
	var words_dst: Array = element[Global.current_lang_dst];
	var txt_src: String = "; ".join(PackedStringArray(words_src));
	var txt_dst: String = "; ".join(PackedStringArray(words_dst));
	#
	var ask_src: bool = Global.current_quiz_question_sens == Global.QUIZ_SENS_SRC_DST;
	var score: float = Lib.score_input_answer(user_input, element, ask_src);
	# Affichage de la bonne réponse
	var from_lang: String = Global.current_lang_src if ask_src else Global.current_lang_dst;
	var to_lang: String = Global.current_lang_dst if ask_src else Global.current_lang_src;
	var from_txt: String = txt_src if ask_src else txt_dst;
	var to_txt: String = txt_dst if ask_src else txt_src;
	%Label_Reponse.text = tr("The translation of %s (%s) into (%s) is: %s") % [
		from_txt, from_lang, to_lang, to_txt
	];
	# Affichage du score
	%Label_Score.text = tr("Score: %.1f") % [score];
	_last_answer_was_wrong = score < REPEAT_WRONG_THRESHOLD;
	%Label_RepeatPrompt.visible = _last_answer_was_wrong;
	%BtRepeat.visible = _last_answer_was_wrong;
	%BtRepeat.text = tr("Repeat this question");
	if _last_answer_was_wrong:
		%Bt_Next_Question.text = tr("Oh, never mind... Next question");
	else:
		%Bt_Next_Question.text = tr("next question");
	#
	var quiz_type: String = (
		"assessment" if Global.quiz_is_level_assessment else "input"
	);
	Lib.submit_quiz_answer(score, quiz_type);
	if Global.quiz_is_level_assessment:
		%Label_Confusion.text = "";
		%Label_Confusion.visible = false;
	else:
		var confusion: Dictionary = Lib.find_confused_element(
			user_input,
			Global.current_quiz_element,
			ask_src,
			score
		);
		var has_confusion: bool = not confusion.is_empty();
		if has_confusion:
			Lib.record_confusion_penalty(confusion, "input");
			%Label_Confusion.text = tr(
				"You wrote the translation of another word: %s"
			) % str(confusion.get("word", ""));
		else:
			%Label_Confusion.text = "";
		%Label_Confusion.visible = has_confusion;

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
	%LineEdit.text = "";
	%LineEdit_Repeat.text = "";
	%Label_Confusion.visible = false;
	_current_element_is_new = QuizLib.is_element_first_time(Global.current_quiz_element);
	#
	var ask_src: bool = Global.current_quiz_question_sens == Global.QUIZ_SENS_SRC_DST;
	var to_lang: String = Global.current_lang_dst if ask_src else Global.current_lang_src;
	var from_lang: String = Global.current_lang_src if ask_src else Global.current_lang_dst;
	var question_txt: String = txt_src if ask_src else txt_dst;
	%Label_Question.text = tr("Translate into [%s]: %s (%s)") % [
		to_lang, question_txt, from_lang
	];
	_update_repeat_question_label();

#
func _update_repeat_question_label() -> void:
	var element: Dictionary = Global.quiz_all_elements[Global.current_quiz_element];
	var words_src: Array = element[Global.current_lang_src];
	var words_dst: Array = element[Global.current_lang_dst];
	var txt_src: String = "; ".join(PackedStringArray(words_src));
	var txt_dst: String = "; ".join(PackedStringArray(words_dst));
	var ask_src: bool = Global.current_quiz_question_sens == Global.QUIZ_SENS_SRC_DST;
	var to_lang: String = Global.current_lang_dst if ask_src else Global.current_lang_src;
	var from_lang: String = Global.current_lang_src if ask_src else Global.current_lang_dst;
	var question_txt: String = txt_src if ask_src else txt_dst;
	%Label_Repeat_Question.text = tr("Translate into [%s]: %s (%s)") % [
		to_lang, question_txt, from_lang
	];

#
func update_display() -> void:
	#
	%Quiz_State_0.visible = false;
	%Quiz_State_1.visible = false;
	%Quiz_State_2.visible = false;
	%Quiz_State_3.visible = false;
	%Quiz_State_4.visible = false;
	%Quiz_State_5.visible = false;
	#
	if current_quiz_state == 0:
		%Quiz_State_0.visible = true;
	elif current_quiz_state == 1:
		%Quiz_State_1.visible = true;
	elif current_quiz_state == 2:
		%Quiz_State_2.visible = true;
	elif current_quiz_state == 3:
		%Quiz_State_3.visible = true;
	elif current_quiz_state == 4:
		%Quiz_State_4.visible = true;
	elif current_quiz_state == 5:
		%Quiz_State_5.visible = true;
	#
	_update_first_time_notice();
	_update_repeat_phase_display();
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
		%Bt_Start_quiz.grab_focus();
	elif current_quiz_state == 1:
		%LineEdit.grab_focus();
	elif current_quiz_state == 2:
		if %BtRepeat.visible:
			%BtRepeat.grab_focus();
		else:
			%Bt_Next_Question.grab_focus();
	elif current_quiz_state == 4:
		%LineEdit_Repeat.grab_focus();
	elif current_quiz_state == 5:
		if %Bt_Continue_Repeat.visible:
			%Bt_Continue_Repeat.grab_focus();
		elif %Bt_Repeat_Next_Question.visible:
			%Bt_Repeat_Next_Question.grab_focus();
		elif %Bt_Abandon_Repeat.visible:
			%Bt_Abandon_Repeat.grab_focus();

#
func _update_quiz_status() -> void:
	%QuizStatusLabel.visible = current_quiz_state > 0;
	%QuizStatusLabel.text = Lib.format_quiz_status(
		Lib.get_status_snapshot()
	);

#
func _repeat_langs_and_texts() -> Dictionary:
	var element: Dictionary = Global.quiz_all_elements[Global.current_quiz_element];
	var words_src: Array = element[Global.current_lang_src];
	var words_dst: Array = element[Global.current_lang_dst];
	var txt_src: String = "; ".join(PackedStringArray(words_src));
	var txt_dst: String = "; ".join(PackedStringArray(words_dst));
	var ask_src: bool = Global.current_quiz_question_sens == Global.QUIZ_SENS_SRC_DST;
	return {
		"ask_src": ask_src,
		"from_lang": Global.current_lang_src if ask_src else Global.current_lang_dst,
		"to_lang": Global.current_lang_dst if ask_src else Global.current_lang_src,
		"from_txt": txt_src if ask_src else txt_dst,
		"to_txt": txt_dst if ask_src else txt_src,
	};

#
func _start_repeat_cycle() -> void:
	current_quiz_state = 3;
	_repeat_phase = 0;
	_repeat_phase_elapsed = 0.0;
	_repeat_answer_input = "";
	_repeat_last_correct = false;
	%LineEdit_Repeat.text = "";
	_update_repeat_phase_display();
	update_display();

#
func _update_repeat_phase_display() -> void:
	if %Label_Repeat_Phase == null:
		return;
	if current_quiz_state != 3:
		return;
	var data: Dictionary = _repeat_langs_and_texts();
	if _repeat_phase == 0:
		%Label_Repeat_Phase.text = tr("Memorize the word and its translation");
		%Label_Repeat_Word.text = "%s (%s) = %s (%s)" % [
			str(data["from_txt"]),
			str(data["from_lang"]),
			str(data["to_txt"]),
			str(data["to_lang"]),
		];
		var duration: float = maxf(repeat_memorize_seconds, 0.0001);
		var progress: float = clampf(_repeat_phase_elapsed / duration, 0.0, 1.0);
		%ProgressBar_Repeat_Learn.value = progress * 100.0;
		%ProgressBar_Repeat_Wait.value = 0.0;
		%Label_Repeat_Time.text = "%.1f s" % maxf(
			repeat_memorize_seconds - _repeat_phase_elapsed,
			0.0
		);
	else:
		%Label_Repeat_Phase.text = tr("Wait before answering");
		%Label_Repeat_Word.text = "%s (%s)" % [
			str(data["from_txt"]),
			str(data["from_lang"]),
		];
		var wait_duration: float = maxf(repeat_wait_seconds, 0.0001);
		var wait_progress: float = clampf(
			_repeat_phase_elapsed / wait_duration, 0.0, 1.0
		);
		%ProgressBar_Repeat_Learn.value = 100.0;
		%ProgressBar_Repeat_Wait.value = wait_progress * 100.0;
		%Label_Repeat_Time.text = "%.1f s" % maxf(
			repeat_wait_seconds - _repeat_phase_elapsed,
			0.0
		);

#
func _process(delta: float) -> void:
	if current_quiz_state == 3:
		advance_repeat_timer(delta);

#
func advance_repeat_timer(delta: float) -> void:
	if current_quiz_state != 3:
		return;
	var remaining_delta: float = maxf(delta, 0.0);
	while current_quiz_state == 3:
		var duration: float = (
			repeat_memorize_seconds if _repeat_phase == 0 else repeat_wait_seconds
		);
		if duration <= 0.0:
			if _repeat_phase == 0:
				_repeat_phase = 1;
				_repeat_phase_elapsed = 0.0;
				continue;
			_enter_repeat_answer_state();
			return;
		var needed: float = duration - _repeat_phase_elapsed;
		if remaining_delta < needed:
			_repeat_phase_elapsed += remaining_delta;
			_update_repeat_phase_display();
			return;
		remaining_delta -= needed;
		if _repeat_phase == 0:
			_repeat_phase = 1;
			_repeat_phase_elapsed = 0.0;
		else:
			_enter_repeat_answer_state();
			return;

#
func _enter_repeat_answer_state() -> void:
	current_quiz_state = 4;
	%LineEdit_Repeat.text = "";
	_update_repeat_question_label();
	update_display();

#
func _show_repeat_result() -> void:
	current_quiz_state = 5;
	var user_input: String = %LineEdit_Repeat.text;
	_repeat_answer_input = user_input;
	var element: Dictionary = Global.quiz_all_elements[Global.current_quiz_element];
	var data: Dictionary = _repeat_langs_and_texts();
	var score: float = Lib.score_input_answer(
		user_input,
		element,
		bool(data["ask_src"])
	);
	_repeat_last_score = score;
	_repeat_last_correct = score >= REPEAT_WRONG_THRESHOLD;
	%Label_Repeat_Result.text = (
		tr("Correct! You found the translation.")
		if _repeat_last_correct
		else tr("Not yet. Look at the word and try again.")
	);
	%Label_Repeat_Your_Answer.text = tr("Your answer was: %s") % [user_input];
	%Label_Repeat_Correct_Answer.text = tr(
		"The translation of %s (%s) into (%s) is: %s"
	) % [
		str(data["from_txt"]),
		str(data["from_lang"]),
		str(data["to_lang"]),
		str(data["to_txt"]),
	];
	%Label_Repeat_Score.text = tr("Score: %.1f") % [score];
	%Label_Repeat_NoPoints.text = tr("This repetition does not add points.");
	%Bt_Abandon_Repeat.visible = not _repeat_last_correct;
	%Bt_Continue_Repeat.visible = not _repeat_last_correct;
	%Bt_Repeat_Next_Question.visible = _repeat_last_correct;

#
func _on_bt_stop_quiz_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_result.tscn");

#
func _on_bt_start_quiz_pressed() -> void:
	if not Global.quiz_is_level_assessment:
		Lib.init_quiz_variables();
	next_stage_quiz();


func _on_bt_validate_pressed() -> void:
	next_stage_quiz();


func _on_bt_next_question_pressed() -> void:
	next_stage_quiz();


func _on_bt_repeat_pressed() -> void:
	if current_quiz_state == 2 and _last_answer_was_wrong:
		_start_repeat_cycle();


func _on_bt_abandon_repeat_pressed() -> void:
	if current_quiz_state == 5:
		next_stage_quiz();


func _on_bt_continue_repeat_pressed() -> void:
	if current_quiz_state == 5:
		_start_repeat_cycle();


func _on_bt_repeat_next_question_pressed() -> void:
	if current_quiz_state == 5:
		next_stage_quiz();


func _on_line_edit_text_submitted(_new_text: String) -> void:
	if current_quiz_state == 1 or current_quiz_state == 4:
		next_stage_quiz();


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled();
		_on_bt_stop_quiz_pressed();


func _exit_tree() -> void:
	Tracking.flush();
