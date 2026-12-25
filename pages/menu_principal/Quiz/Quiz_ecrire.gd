extends Control

const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd");


"""
Quiz states:
	0: non started
	1: started, question with input displayed
	2: started, answer with score displayed
"""
var current_quiz_state: int = 0;

@onready var _title_label: Label = %Titre;
@onready var _difficulty_label: Label = %DifficultyLabel;


func _ready() -> void:
	%LineEdit.placeholder_text = tr("Your answer here");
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
func next_stage_quiz() -> void:
	#
	if current_quiz_state == 0:
		if not init_quiz_turn():
			return;
		init_quiz_display();
	elif current_quiz_state == 1:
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
	elif current_quiz_state == 2:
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
	%LineEdit.text = "";
	%Label_Confusion.visible = false;
	#
	var ask_src: bool = Global.current_quiz_question_sens == Global.QUIZ_SENS_SRC_DST;
	var to_lang: String = Global.current_lang_dst if ask_src else Global.current_lang_src;
	var from_lang: String = Global.current_lang_src if ask_src else Global.current_lang_dst;
	var question_txt: String = txt_src if ask_src else txt_dst;
	%Label_Question.text = tr("Translate into [%s]: %s (%s)") % [
		to_lang, question_txt, from_lang
	];

#
func update_display() -> void:
	#
	%Quiz_State_0.visible = false;
	%Quiz_State_1.visible = false;
	%Quiz_State_2.visible = false;
	#
	if current_quiz_state == 0:
		%Quiz_State_0.visible = true;
	elif current_quiz_state == 1:
		%Quiz_State_1.visible = true;
	elif current_quiz_state == 2:
		%Quiz_State_2.visible = true;
	#
	_update_quiz_status();
	_update_difficulty_label();
	_focus_active_control();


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
		%Bt_Next_Question.grab_focus();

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
func _on_bt_start_quiz_pressed() -> void:
	if not Global.quiz_is_level_assessment:
		Lib.init_quiz_variables();
	next_stage_quiz();


func _on_bt_validate_pressed() -> void:
	next_stage_quiz();


func _on_bt_next_question_pressed() -> void:
	next_stage_quiz();


func _on_line_edit_text_submitted(_new_text: String) -> void:
	if current_quiz_state == 1:
		next_stage_quiz();


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled();
		_on_bt_stop_quiz_pressed();


func _exit_tree() -> void:
	Tracking.flush();
