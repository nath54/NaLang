extends Control


"""
Quiz states:
	0: non started
	1: started, question with input displayed
	2: started, answer with score displayed
"""
var current_quiz_state: int = 0;


func _ready() -> void:
	%LineEdit.placeholder_text = tr("Your answer here");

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
		if init_quiz_turn():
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
		Lib.submit_quiz_answer(score, "input");
	#
	elif current_quiz_state == 2:
		if init_quiz_turn():
			init_quiz_display();
	#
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
	%LineEdit.grab_focus();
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
func _on_bt_stop_quiz_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_result.tscn");

#
func _on_bt_start_quiz_pressed() -> void:
	#
	Lib.init_quiz_variables();
	#
	next_stage_quiz();


func _on_bt_validate_pressed() -> void:
	next_stage_quiz();


func _on_bt_next_question_pressed() -> void:
	next_stage_quiz();


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("Quiz_Input_Validate") and current_quiz_state in [1, 2]:
		next_stage_quiz();


func _exit_tree() -> void:
	Tracking.flush();
