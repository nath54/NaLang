extends CenterContainer

var resbt = preload("res://pages/menu_principal/Quiz/BoutonAjoutFicheQuiz.tscn");

signal on_fiche_selected(fiche_path: String);

signal on_attempted_lessons_selected(fiche_paths: Array[String]);


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed);
	refresh_list();


func _on_visibility_changed() -> void:
	if visible:
		%StatusLabel.text = "";
		refresh_list();


func refresh_list() -> void:
	for child in %FichesBtContainer.get_children():
		%FichesBtContainer.remove_child(child);
		child.queue_free();
	#
	for fiche_path in Lib.get_fiches_availables_for_theses_langs():
		if not fiche_path in Global.quiz_selected_fiches:
			_add_button(fiche_path);


func _add_button(fiche_path: String) -> void:
	var bt: BoutonAjoutFicheQuiz = resbt.instantiate();
	bt.texte = Lib.get_quiz_source_label(fiche_path);
	bt.fiche_path = fiche_path;
	bt.connect("on_ajout", _on_bt_pressed);
	%FichesBtContainer.add_child(bt);


func _on_bt_pressed(fiche_path: String, bt_node: BoutonAjoutFicheQuiz):
	bt_node.queue_free();
	on_fiche_selected.emit(fiche_path);


func _on_bt_annuler_pressed():
	self.visible = false;


func _on_bt_select_attempted_pressed() -> void:
	var src: String = Global.current_lang_src;
	var dst: String = Global.current_lang_dst;
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	var paths: Array[String] = [];
	for lesson in CurriculumLib.get_curriculum_lessons(curriculum):
		var lesson_id: String = str(lesson.get("id", ""));
		if lesson_id.is_empty():
			continue;
		if not CourseProgress.has_attempts(lesson_id, src, dst):
			continue;
		var sheet_path: String = CurriculumLib.get_lesson_sheet_path(lesson);
		if sheet_path.is_empty() or not FileAccess.file_exists(sheet_path):
			continue;
		if sheet_path in Global.quiz_selected_fiches or sheet_path in paths:
			continue;
		paths.append(sheet_path);
	#
	if paths.is_empty():
		%StatusLabel.text = tr("No attempted lesson sheets to add.");
		return;
	#
	on_attempted_lessons_selected.emit(paths);
	refresh_list();
	%StatusLabel.text = tr("Sheets added: %d") % paths.size();


func on_deselected_fiche(fiche_path: String):
	if visible and not fiche_path in Global.quiz_selected_fiches:
		_add_button(fiche_path);
