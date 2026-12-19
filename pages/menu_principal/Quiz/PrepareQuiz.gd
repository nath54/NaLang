extends Control

#
const OPTS_QUIZ_NB_QTS: Dictionary = {
	0: 5,
	1: 10,
	2: 20
};

#
const BOUTON_AJOUT_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Quiz/BoutonAjoutFicheQuiz.tscn"
);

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
	%HintLabel.text = tr(
		"Questions are weighted toward words you know less. Perfect answers earn a mastery bonus."
	);
	%BtStartQuiz.grab_focus();

#
func _refresh_option_texts() -> void:
	_translate_option_items(%OptNbQts);
	_translate_option_items(%OptType);
	%OptSens.set_item_text(0, Global.current_lang_src + " -> " + Global.current_lang_dst);
	%OptSens.set_item_text(1, Global.current_lang_dst + " -> " + Global.current_lang_src);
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
	#
	var btf: BoutonAjoutFicheQuiz = BOUTON_AJOUT_SCENE.instantiate();
	btf.setup(Lib.get_quiz_source_label(fiche_path), fiche_path, "remove");
	btf.connect("on_ajout", _on_bouton_fiche_deselectionne);
	%FicheBtSelecContainer.add_child(btf);

#
func enleve_fiche_selection(fiche_path: String, node: BoutonAjoutFicheQuiz) -> void:
	Global.quiz_selected_fiches.erase(fiche_path);
	node.queue_free();
	_persist_quiz_selection();

#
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

#
func _on_opt_sens_item_selected(index: int) -> void:
	Global.quiz_sens = index;
	Global.save_settings();

#
func _on_opt_type_item_selected(index: int) -> void:
	Global.quiz_type = index;
	Global.save_settings();

#
func _on_bt_plus_pressed() -> void:
	%AjoutFicheMenu.visible = true;

#
func _on_ajout_fiche_menu_on_fiche_selected(fiche_path: String) -> void:
	if not fiche_path in Global.quiz_selected_fiches:
		ajout_fiche_selection(fiche_path);
		Global.quiz_selected_fiches.append(fiche_path);
		_persist_quiz_selection();
	%AjoutFicheMenu.visible = false;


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
func _on_bouton_fiche_deselectionne(
	fiche_path: String,
	bt_node: BoutonAjoutFicheQuiz
) -> void:
	bt_node.queue_free();
	%AjoutFicheMenu.on_deselected_fiche(fiche_path);
	Global.quiz_selected_fiches.erase(fiche_path);
	_persist_quiz_selection();

#
func _on_bt_start_quiz_pressed() -> void:
	# On ne garde que les fiches qui contiennent les deux langues actuelles.
	Global.quiz_selected_fiches = _sanitized_selection();
	Global.save_settings();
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

#
func _on_opt_nb_qts_item_selected(index: int) -> void:
	Global.quiz_tot_questions = OPTS_QUIZ_NB_QTS[index];
	Global.save_settings();

#
func _on_chk_allow_repetitions_toggled(pressed: bool) -> void:
	Global.current_quiz_allow_repetitions = pressed;
	Global.save_settings();
