extends Control


func _ready() -> void:
	_refresh_texts();
	_refresh_values();
	%ScoreInput.grab_focus();


func _refresh_texts() -> void:
	%Bt_Retour.text = tr("Back");
	%Titre.text = tr("Developer settings");
	%LabelPair.text = tr("Current language pair:");
	%LabelCurrentScore.text = tr("Current difficulty score:");
	%LabelScore.text = tr("New difficulty score (0-100):");
	%ScoreInput.placeholder_text = tr("e.g. 45");
	%BtApplyScore.text = tr("Apply difficulty score");
	%LabelInfo.text = tr(
		"Applying a score sets it for the current pair and marks all lessons "
		+ "and vocabulary at or below this level as mastered."
	);
	%StatusLabel.visible = false;


func _refresh_values() -> void:
	var src: String = Global.current_lang_src;
	var dst: String = Global.current_lang_dst;
	%PairValue.text = "%s → %s" % [src, dst];
	var score: float = AssessmentLib.get_user_score(src, dst);
	if score < 0.0:
		%CurrentScoreValue.text = AssessmentLib.format_score(score);
	else:
		%CurrentScoreValue.text = AssessmentLib.format_score(score);


func _update_status(message: String, is_error: bool = false) -> void:
	%StatusLabel.text = message;
	%StatusLabel.visible = not message.is_empty();
	var color: Color = Color(0.75, 0.1, 0.1) if is_error else Color(0.1, 0.45, 0.15);
	%StatusLabel.add_theme_color_override("font_color", color);


func _on_bt_retour_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://pages/menu_principal/Parametres/MainSettings.tscn"
	);


func _on_bt_apply_score_pressed() -> void:
	var raw: String = %ScoreInput.text.strip_edges().replace(",", ".");
	if raw.is_empty() or not raw.is_valid_float():
		_update_status(
			tr("Enter a valid difficulty score between 0 and 100."),
			true
		);
		return;
	var value: float = raw.to_float();
	if value < 0.0 or value > 100.0:
		_update_status(
			tr("Enter a valid difficulty score between 0 and 100."),
			true
		);
		return;
	var result: Dictionary = AssessmentLib.apply_developer_level(
		Global.current_lang_src,
		Global.current_lang_dst,
		value
	);
	_refresh_values();
	_update_status(
		tr("Difficulty score applied: %s (unlocked %d lessons and %d words).") % [
			AssessmentLib.format_score(float(result.get("score", value))),
			int(result.get("lessons", 0)),
			int(result.get("words", 0)),
		]
	);
	%ScoreInput.text = "";


func _on_score_input_text_submitted(_new_text: String) -> void:
	_on_bt_apply_score_pressed();
