extends Control


"""
Quiz states:
	0: non started
	1: started, question with input displayed
	2: started, answer with score displayed
"""
var current_quiz_state: int = 0;


func _ready() -> void:
	%LineEdit.placeholder_text = tr("Votre réponse ici");

#
func init_quiz_turn() -> bool:
	# On ne lance pas plus de questions que demandé.
	if Global.quiz_nb_current_questions >= Global.quiz_tot_questions:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_result.tscn");
		return false;
	#
	if Global.quiz_sens == Global.QUIZ_SENS_DST_SRC:
		Global.current_quiz_question_sens = Global.QUIZ_SENS_DST_SRC;
	elif Global.quiz_sens == Global.QUIZ_SENS_SRC_DST:
		Global.current_quiz_question_sens = Global.QUIZ_SENS_SRC_DST;
	else:
		Global.current_quiz_question_sens = Global.rng.randi_range(0, 1);
	#
	var element_key: String = Lib.select_quiz_next_question();
	if element_key == "":
		# Plus aucun élément disponible : le quiz est terminé.
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_result.tscn");
		return false;
	#
	Global.current_quiz_element = element_key;
	Global.quiz_nb_current_questions += 1;
	current_quiz_state = 1;
	#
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
		var user_input_traited: String = Lib.traite_txt(user_input);
		var score: float = 0.0;
		# Affichage de votre réponse
		%Label_Votre_Reponse.text = tr("Votre réponse était : %s") % [user_input];
		#
		var txt_src: String = "; ".join(PackedStringArray(Global.quiz_all_elements[Global.current_quiz_element][Global.current_lang_src]));
		var txt_dst: String = "; ".join(PackedStringArray(Global.quiz_all_elements[Global.current_quiz_element][Global.current_lang_dst]));
		#
		if Global.current_quiz_question_sens == Global.QUIZ_SENS_SRC_DST:
			# Calcul du score
			for sol in Global.quiz_all_elements[Global.current_quiz_element][Global.current_lang_dst]:
				var sol_score: float = 1.0 - Lib.normalized_levenshtein_distance(user_input_traited, Lib.traite_txt(sol));
				if sol_score > score:
					score = sol_score;
			# Affichage de la bonne réponse
			%Label_Reponse.text = tr("La traduction de %s (%s) en (%s) est : %s") % [txt_src, Global.current_lang_src, Global.current_lang_dst, txt_dst];
		else:
			# Calcul du score
			for sol in Global.quiz_all_elements[Global.current_quiz_element][Global.current_lang_src]:
				var sol_score: float = 1.0 - Lib.normalized_levenshtein_distance(user_input_traited, Lib.traite_txt(sol));
				if sol_score > score:
					score = sol_score;
			# Affichage de la bonne réponse
			%Label_Reponse.text = tr("La traduction de %s (%s) en (%s) est : %s") % [txt_dst, Global.current_lang_dst, Global.current_lang_src, txt_src];
		# Affichage du score
		%Label_Score.text = tr("Score : %.1f") % [score];
		Global.quiz_score += score;
		Global.current_quiz_done_elements[Global.current_quiz_element] = score;
		Lib.record_current_quiz_answer(score, "input");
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
	var txt_src: String = "; ".join(PackedStringArray(Global.quiz_all_elements[Global.current_quiz_element][Global.current_lang_src]));
	var txt_dst: String = "; ".join(PackedStringArray(Global.quiz_all_elements[Global.current_quiz_element][Global.current_lang_dst]));
	#
	%LineEdit.text = "";
	%LineEdit.grab_focus();
	#
	if Global.current_quiz_question_sens == Global.QUIZ_SENS_SRC_DST:
		%Label_Question.text = tr("Veuillez traduire en [%s] : %s (%s)") % [Global.current_lang_dst, txt_src, Global.current_lang_src];
	else:
		%Label_Question.text = tr("Veuillez traduire en [%s] : %s (%s)") % [Global.current_lang_src, txt_dst, Global.current_lang_dst];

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
func _on_bt_start_quiz_pressed():
	#
	Lib.init_quiz_variables();
	#
	next_stage_quiz();


func _on_bt_validate_pressed():
	next_stage_quiz();


func _on_bt_next_question_pressed():
	next_stage_quiz();


func _input(event):
	if Input.is_action_just_pressed("Quiz_Input_Validate") and current_quiz_state in [1, 2]:
		next_stage_quiz();


func _exit_tree() -> void:
	Tracking.flush();


