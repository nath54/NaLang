extends Control

const LessonPlanLibScript = preload("res://global/modules/LessonPlanLib.gd");

#
const OPTS_QUIZ_NB_QTS: Dictionary = {
	0: 5,
	1: 10,
	2: 20
};

var _cap_lesson_course_path: String = "";

#
func _ready() -> void:
	#
	var sanitized: Array[String] = _sanitized_selection();
	if sanitized != Global.quiz_selected_fiches:
		Global.quiz_selected_fiches = sanitized;
		Global.save_settings();
	#
	for sf in Global.quiz_selected_fiches:
		ajout_fiche_selection(sf)
	#
	_refresh_option_texts();
	_update_selected_sheets_count();
	#
	%OptSens.select(Global.quiz_sens);
	%OptType.select(Global.quiz_type);
	%ChkAllowRepetitions.set_pressed_no_signal(
		Global.current_quiz_allow_repetitions
	);
	#
	var idx_opt_nb_qts: int = -1;
	#
	for idx_opt in OPTS_QUIZ_NB_QTS.keys():
		if OPTS_QUIZ_NB_QTS[idx_opt] == Global.quiz_tot_questions:
			idx_opt_nb_qts = idx_opt;
			break;
	#
	if idx_opt_nb_qts == -1:
		idx_opt_nb_qts = 1;
		Global.quiz_tot_questions = OPTS_QUIZ_NB_QTS[idx_opt_nb_qts];
	#
	%OptNbQts.select(idx_opt_nb_qts);
	%Bt_go_cap_lesson.pressed.connect(_on_bt_go_cap_lesson_pressed);
	_refresh_cap_warning();
	%BtStartQuiz.grab_focus();

#
func _refresh_option_texts() -> void:
	_translate_option_items(%OptNbQts);
	_translate_option_items(%OptType);
	%OptSens.set_item_text(0, Global.current_lang_src + " → " + Global.current_lang_dst);
	%OptSens.set_item_text(1, Global.current_lang_dst + " → " + Global.current_lang_src);
	%OptSens.set_item_text(2, tr("both directions"));
	%ChkAllowRepetitions.text = tr("Allow repetitions");


func _translate_option_items(option: OptionButton) -> void:
	for i in range(option.item_count):
		option.set_item_text(i, tr(option.get_item_text(i)));


func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/MainMenu.tscn");

#
func ajout_fiche_selection(fiche_path: String) -> void:
	if not fiche_path in Global.loaded_fiches:
		Lib.charge_fiche(fiche_path);

func remove_fiche_selection(fiche_path: String) -> void:
	if fiche_path in Global.loaded_fiches:
		Lib.forget_fiche(fiche_path);

#
func _refresh_cap_warning() -> void:
	var progress: Dictionary = LessonPlanLibScript.evaluate_progression(
		Global.current_lang_src,
		Global.current_lang_dst
	);
	if bool(progress.get("capped", false)):
		%CapWarningLabel.text = tr(
			"Progression score capped by lesson: %s (difficulty %d). "
			+ "Your displayed progression score will not increase further, "
			+ "but you can keep practicing."
		) % [
			str(progress.get("cap_lesson_title", "")),
			int(progress.get("cap_difficulty", 0)),
		];
		_cap_lesson_course_path = str(progress.get("cap_course_path", ""));
		%CapWarningLabel.visible = true;
	else:
		_cap_lesson_course_path = "";
		%CapWarningLabel.text = "";
		%CapWarningLabel.visible = false;


func _sanitized_selection() -> Array[String]:
	return Lib.sanitize_selected_fiches(
		Global.quiz_selected_fiches,
		Global.current_lang_src,
		Global.current_lang_dst
	);

#
func _persist_quiz_selection() -> void:
	Global.quiz_selected_fiches = _sanitized_selection();
	Global.save_settings();
	_update_selected_sheets_count();


func _update_selected_sheets_count() -> void:
	if %TextNbSheets != null:
		%TextNbSheets.text = tr("Selected sheets: %d") % Global.quiz_selected_fiches.size();

#
func _on_opt_sens_item_selected(index: int) -> void:
	Global.quiz_sens = index;
	Global.save_settings();

#
func _on_opt_type_item_selected(index: int) -> void:
	Global.quiz_type = index;
	Global.save_settings();

#
func _on_ajout_fiche_menu_on_fiche_selected(fiche_path: String) -> void:
	if not fiche_path in Global.quiz_selected_fiches:
		ajout_fiche_selection(fiche_path);
		Global.quiz_selected_fiches.append(fiche_path);
		_persist_quiz_selection();


func _on_ajout_fiche_menu_on_fiche_removed(fiche_path: String) -> void:
	if fiche_path in Global.quiz_selected_fiches:
		remove_fiche_selection(fiche_path);
		Global.quiz_selected_fiches.erase(fiche_path);
		_persist_quiz_selection();

func _on_attempted_lessons_selected(fiche_paths: Array[String]) -> void:
	var added: bool = false;
	for fiche_path in fiche_paths:
		if fiche_path in Global.quiz_selected_fiches:
			continue;
		ajout_fiche_selection(fiche_path);
		Global.quiz_selected_fiches.append(fiche_path);
		added = true;
	if added:
		_persist_quiz_selection();

#
func _on_bt_start_quiz_pressed() -> void:
	# Lesson caps only warn about the level score; they never block quizzes.
	# On ne garde que les fiches qui contiennent les deux langues actuelles.
	Global.quiz_selected_fiches = _sanitized_selection();
	Global.save_settings();
	_update_selected_sheets_count();
	#
	if Global.quiz_selected_fiches.is_empty():
		%PopUpNoFicheSelected.visible = true;
		%Bt_ok.grab_focus();
		return;
	#
	if Global.quiz_type == Global.QUIZ_TYPE_CARTES:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_cartes.tscn");
	elif Global.quiz_type == Global.QUIZ_TYPE_INPUT:
		get_tree().change_scene_to_file("res://pages/menu_principal/Quiz/Quiz_ecrire.tscn");

#
func _on_bt_ok_pressed() -> void:
	%PopUpNoFicheSelected.visible = false;
	%BtStartQuiz.grab_focus();


func _on_bt_go_cap_lesson_pressed() -> void:
	if _cap_lesson_course_path.is_empty():
		return;
	Global.course_return_path = _cap_lesson_course_path;
	get_tree().change_scene_to_file(
		"res://pages/menu_principal/NotionsImportantes/Cours.tscn"
	);

#
func _on_opt_nb_qts_item_selected(index: int) -> void:
	Global.quiz_tot_questions = OPTS_QUIZ_NB_QTS[index];
	Global.save_settings();

#
func _on_chk_allow_repetitions_toggled(pressed: bool) -> void:
	Global.current_quiz_allow_repetitions = pressed;
	Global.save_settings();


func _on_bt_select_sheets_pressed() -> void:
	%AjoutFicheMenu.visible = true;
