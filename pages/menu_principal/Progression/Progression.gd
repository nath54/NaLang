extends Control

# Focused progression page for a lesson, a sheet or one word.
# Data comes from ProgressionLib; this controller only feeds templates.

const PROGRESSION_WORD_ROW_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Progression/ProgressionWordRow.tscn"
);
const PROGRESSION_INFO_ROW_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Progression/ProgressionInfoRow.tscn"
);
const STATS_WORD_ROW_SCENE: PackedScene = preload(
	"res://pages/menu_principal/Statistiques/StatsWordRow.tscn"
);

@onready var _scroll: ScrollContainer = %Scroll;
@onready var _back_label: Label = %BackLabel;
@onready var _page_title: Label = %PageTitle;
@onready var _subtitle_label: Label = %SubtitleLabel;
@onready var _hint_label: Label = %HintLabel;
@onready var _curve_title: Label = %CurveTitle;
@onready var _curve: StatsCurve = %ProgressionCurve;
@onready var _detail_title: Label = %DetailTitle;
@onready var _detail_hint: Label = %DetailHint;
@onready var _detail_list: VBoxContainer = %DetailList;
@onready var _detail_empty: Label = %DetailEmpty;
@onready var _secondary_title: Label = %SecondaryTitle;
@onready var _secondary_list: VBoxContainer = %SecondaryList;
@onready var _secondary_empty: Label = %SecondaryEmpty;
@onready var _cards: Array[StatsCard] = [
	%Card1 as StatsCard,
	%Card2 as StatsCard,
	%Card3 as StatsCard,
	%Card4 as StatsCard,
	%Card5 as StatsCard,
	%Card6 as StatsCard,
	%Card7 as StatsCard,
	%Card8 as StatsCard,
];


func _ready() -> void:
	_back_label.text = tr("Back");
	_curve_title.text = tr("Progression over time");
	_load_current_target();


func _load_current_target() -> void:
	var target: Dictionary = Global.progression_target;
	if target.is_empty():
		_page_title.text = tr("Progression");
		_subtitle_label.visible = false;
		_hint_label.text = tr(
			"Select a lesson, sheet or word to see its progression."
		);
		_curve.set_curve([], 0);
		_clear_list(_detail_list);
		_detail_title.visible = false;
		_detail_hint.visible = false;
		_detail_empty.visible = false;
		_secondary_title.visible = false;
		_secondary_list.visible = false;
		_secondary_empty.visible = false;
		for card in _cards:
			card.visible = false;
		UiLib.configure_scroll_touch(_scroll);
		return;
	#
	var target_type: String = str(target.get("type", ""));
	var src: String = Global.current_lang_src;
	var dst: String = Global.current_lang_dst;
	var data: Dictionary = {};
	if target_type == "lesson":
		var curriculum: Dictionary = Lib.load_curriculum(src, dst);
		var lesson: Dictionary = Lib.find_lesson(
			curriculum,
			str(target.get("lesson_id", ""))
		);
		if lesson.is_empty():
			var course_path: String = str(target.get("course_path", ""));
			if not course_path.is_empty():
				lesson = Lib.find_lesson_by_course(curriculum, course_path, src, dst);
		data = Lib.build_lesson_progression(lesson, src, dst);
	elif target_type == "sheet":
		data = Lib.build_sheet_progression(
			str(target.get("sheet_path", "")),
			src,
			dst
		);
	elif target_type == "word":
		data = Lib.build_word_progression(
			str(target.get("sheet_path", "")),
			str(target.get("element_id", "")),
			src,
			dst
		);
	_apply_data(data, target_type);
	UiLib.configure_scroll_touch(_scroll);
	_scroll.set_deferred("scroll_vertical", 0);


func _apply_data(data: Dictionary, target_type: String) -> void:
	_clear_list(_detail_list);
	_clear_list(_secondary_list);
	_detail_title.visible = false;
	_detail_hint.visible = false;
	_detail_empty.visible = false;
	_secondary_title.visible = false;
	_secondary_list.visible = false;
	_secondary_empty.visible = false;
	for card in _cards:
		card.visible = false;
	#
	var overview: Dictionary = data.get("overview", {});
	var curve: Array = data.get("curve", []);
	_curve.set_curve(curve, 0);
	#
	if target_type == "lesson":
		_apply_lesson(data, overview);
	elif target_type == "sheet":
		_apply_sheet(data, overview);
	elif target_type == "word":
		_apply_word(data, overview);
	else:
		_page_title.text = tr("Progression");
		_subtitle_label.visible = false;
		_hint_label.text = tr(
			"Select a lesson, sheet or word to see its progression."
		);


func _apply_lesson(data: Dictionary, overview: Dictionary) -> void:
	var title: String = str(data.get("title", ""));
	_page_title.text = title if not title.is_empty() else tr("Lesson progression");
	_subtitle_label.text = tr("Lesson progression");
	_subtitle_label.visible = true;
	var mastery: Dictionary = data.get("mastery", {});
	var exercise_mastery: Dictionary = data.get("exercise_mastery", {});
	var sheet_mastery: Dictionary = data.get("sheet_mastery", {});
	var has_data: bool = bool(data.get("has_data", false));
	if not has_data:
		_hint_label.text = tr(
			"No activity yet for this lesson. Practice or validate its sheet to see progression."
		);
	else:
		var threshold_pct: int = int(round(Lib.get_green_threshold() * 100.0));
		_hint_label.text = tr(
			"Lesson mastery requires both exercises and the lesson quiz to reach %d %%."
		) % threshold_pct;
	_set_card(
		0,
		tr("Overall mastery"),
		_format_percent(mastery.get("score", 0.0)),
		tr("Coverage: %d %%") % _percent(mastery.get("coverage", 0.0))
	);
	_set_card(
		1,
		tr("Exercise mastery"),
		_format_percent(exercise_mastery.get("score", 0.0)),
		tr("Attempted: %d / %d") % [
			int(exercise_mastery.get("attempted", 0)),
			int(exercise_mastery.get("total", 0)),
		]
	);
	_set_card(
		2,
		tr("Lesson sheet"),
		_format_percent(sheet_mastery.get("score", 0.0)),
		tr("Attempted: %d / %d") % [
			int(sheet_mastery.get("attempted", 0)),
			int(sheet_mastery.get("total", 0)),
		]
	);
	_set_card(
		3,
		tr("Answers"),
		str(int(overview.get("answers", 0))),
		tr("Perfect answers: %d") % int(overview.get("perfect_answers", 0))
	);
	_set_card(
		4,
		tr("Success rate"),
		_format_percent(overview.get("success_rate", 0.0)),
		tr("Sessions: %d") % int(overview.get("sessions", 0))
	);
	_set_card(
		5,
		tr("Study time"),
		_format_duration(int(overview.get("study_ms", 0))),
		tr("Average: %s") % _format_duration(
			int(round(float(overview.get("average_ms", 0.0))))
		)
	);
	_set_card(
		6,
		tr("Active days"),
		str(int(overview.get("active_days", 0))),
		tr("Best streak: %d days") % int(overview.get("best_streak", 0))
	);
	_set_card(
		7,
		tr("Last activity"),
		_or_dash(str(overview.get("last_activity_date", ""))),
		tr("Current streak: %d") % int(overview.get("current_streak", 0))
	);
	#
	_detail_title.text = tr("Subtopics");
	_detail_title.visible = true;
	var subtopics: Array = data.get("subtopics", []);
	if subtopics.is_empty():
		_detail_empty.text = tr("No exercises for this lesson.");
		_detail_empty.visible = true;
		return;
	for raw_subtopic in subtopics:
		if typeof(raw_subtopic) != TYPE_DICTIONARY:
			continue;
		var subtopic: Dictionary = raw_subtopic;
		var row: StatsWordRow = STATS_WORD_ROW_SCENE.instantiate() as StatsWordRow;
		row.setup(
			str(subtopic.get("title", "")),
			tr("Exercises: %d / %d") % [
				int(subtopic.get("attempted", 0)),
				int(subtopic.get("total", 0)),
			],
			float(subtopic.get("score", 0.0)),
			_format_percent(subtopic.get("score", 0.0)),
			bool(subtopic.get("has_data", false))
		);
		_detail_list.add_child(row);


func _apply_sheet(data: Dictionary, overview: Dictionary) -> void:
	var title: String = str(data.get("title", ""));
	_page_title.text = tr("Sheet: %s") % title if not title.is_empty() else tr("Sheet progression");
	_subtitle_label.text = tr("Sheet progression");
	_subtitle_label.visible = true;
	var has_data: bool = bool(data.get("has_data", false));
	if not has_data:
		_hint_label.text = tr(
			"No activity yet for this sheet. Practice it in Quiz to see progression."
		);
	else:
		_hint_label.text = tr("Tap a word to see its detailed progression.");
	_set_card(
		0,
		tr("Overall mastery"),
		_format_percent(overview.get("average_mastery", 0.0)),
		tr("Coverage: %d %%") % _percent(overview.get("coverage", 0.0))
	);
	_set_card(
		1,
		tr("Mastered"),
		"%d / %d" % [
			int(overview.get("mastered", 0)),
			int(overview.get("total_words", 0)),
		],
		tr("Seen: %d") % int(overview.get("seen_words", 0))
	);
	_set_card(
		2,
		tr("In progress"),
		str(int(overview.get("in_progress", 0))),
		tr("To review: %d") % int(overview.get("needs_review", 0))
	);
	_set_card(
		3,
		tr("To review"),
		str(int(overview.get("needs_review", 0))),
		tr("Available: %d") % int(overview.get("total_words", 0))
	);
	_set_card(
		4,
		tr("Success rate"),
		_format_percent(overview.get("success_rate", 0.0)),
		tr("Perfect answers: %d") % int(overview.get("perfect_answers", 0))
	);
	_set_card(
		5,
		tr("Answers"),
		str(int(overview.get("answers", 0))),
		tr("Sessions: %d") % int(overview.get("sessions", 0))
	);
	_set_card(
		6,
		tr("Study time"),
		_format_duration(int(overview.get("study_ms", 0))),
		tr("Average: %s") % _format_duration(
			int(round(float(overview.get("average_ms", 0.0))))
		)
	);
	_set_card(
		7,
		tr("Last activity"),
		_or_dash(str(overview.get("last_activity_date", ""))),
		tr("Active days: %d") % int(overview.get("active_days", 0))
	);
	#
	_detail_title.text = tr("Words");
	_detail_title.visible = true;
	var words: Array = data.get("words", []);
	if words.is_empty():
		_detail_empty.text = tr("No words in this sheet for the current language pair.");
		_detail_empty.visible = true;
		return;
	for raw_word in words:
		if typeof(raw_word) != TYPE_DICTIONARY:
			continue;
		var word: Dictionary = raw_word;
		var detail_parts: PackedStringArray = [];
		var translation: String = str(word.get("translation", ""));
		if not translation.is_empty():
			detail_parts.append(translation);
		if bool(word.get("has_data", false)):
			detail_parts.append(tr("Attempts: %d") % int(word.get("tries", 0)));
		else:
			detail_parts.append(tr("Not practiced yet"));
		var row: ProgressionWordRow = (
			PROGRESSION_WORD_ROW_SCENE.instantiate() as ProgressionWordRow
		);
		row.setup(
			str(word.get("word", "")),
			" · ".join(detail_parts),
			float(word.get("score", 0.0)),
			_format_percent(word.get("score", 0.0)),
			bool(word.get("has_data", false))
		);
		row.pressed.connect(
			_on_word_row_pressed.bind(str(word.get("element_id", "")))
		);
		_detail_list.add_child(row);


func _apply_word(data: Dictionary, overview: Dictionary) -> void:
	var word: String = str(data.get("word", data.get("title", "")));
	var translation: String = str(data.get("translation", ""));
	_page_title.text = word if not word.is_empty() else tr("Word progression");
	_subtitle_label.text = translation if not translation.is_empty() else tr("Word progression");
	_subtitle_label.visible = true;
	var has_data: bool = bool(data.get("has_data", false));
	if not has_data:
		_hint_label.text = tr("No answers yet for this word.");
	else:
		_hint_label.text = tr("Recent answers and confusions are shown below.");
	var direction: Dictionary = data.get("direction", {});
	var recall: Dictionary = direction.get("recall", {});
	var recognition: Dictionary = direction.get("recognition", {});
	_set_card(
		0,
		tr("Overall mastery"),
		_format_percent(overview.get("average_mastery", 0.0)),
		tr("Seen: %d") % int(overview.get("seen_words", 0))
	);
	_set_card(
		1,
		tr("Recall"),
		_format_percent(recall.get("score", 0.0)),
		tr("Answers: %d") % int(recall.get("answers", 0))
	);
	_set_card(
		2,
		tr("Recognition"),
		_format_percent(recognition.get("score", 0.0)),
		tr("Answers: %d") % int(recognition.get("answers", 0))
	);
	_set_card(
		3,
		tr("Answers"),
		str(int(overview.get("answers", 0))),
		tr("Perfect answers: %d") % int(overview.get("perfect_answers", 0))
	);
	_set_card(
		4,
		tr("Success rate"),
		_format_percent(overview.get("success_rate", 0.0)),
		""
	);
	_set_card(
		5,
		tr("Study time"),
		_format_duration(int(overview.get("study_ms", 0))),
		tr("Average: %s") % _format_duration(
			int(round(float(overview.get("average_ms", 0.0))))
		)
	);
	_set_card(
		6,
		tr("Active days"),
		str(int(overview.get("active_days", 0))),
		tr("Best streak: %d days") % int(overview.get("best_streak", 0))
	);
	_set_card(
		7,
		tr("Last activity"),
		_or_dash(str(overview.get("last_activity_date", ""))),
		tr("Current streak: %d") % int(overview.get("current_streak", 0))
	);
	#
	_detail_title.text = tr("Frequent confusions");
	_detail_title.visible = true;
	_detail_hint.text = tr("Words often mixed with this one.");
	_detail_hint.visible = true;
	var confusions: Array = data.get("confusions", []);
	if confusions.is_empty():
		_detail_empty.text = tr("No confusion recorded for this word yet.");
		_detail_empty.visible = true;
	else:
		for raw_confusion in confusions:
			if typeof(raw_confusion) != TYPE_DICTIONARY:
				continue;
			var confusion: Dictionary = raw_confusion;
			var row: ProgressionInfoRow = (
				PROGRESSION_INFO_ROW_SCENE.instantiate() as ProgressionInfoRow
			);
			row.setup(
				str(confusion.get("word", "")),
				tr("Confused %d times") % int(confusion.get("count", 0))
			);
			_detail_list.add_child(row);
	#
	_secondary_title.text = tr("Recent answers");
	_secondary_title.visible = true;
	_secondary_list.visible = true;
	var recent: Array = data.get("recent", []);
	if recent.is_empty():
		_secondary_empty.text = tr("No recent answers for this word.");
		_secondary_empty.visible = true;
		return;
	for raw_record in recent:
		if typeof(raw_record) != TYPE_DICTIONARY:
			continue;
		var record: Dictionary = raw_record;
		var direction_key: String = str(record.get("direction", ""));
		var direction_label: String = tr("Recognition") if direction_key == "recognition" else tr("Recall");
		var row: ProgressionInfoRow = (
			PROGRESSION_INFO_ROW_SCENE.instantiate() as ProgressionInfoRow
		);
		var timestamp: int = int(record.get("ts", 0));
		var date_text: String = (
			Time.get_datetime_string_from_unix_time(timestamp)
			if timestamp > 0
			else "—"
		);
		row.setup(
			"%s — %s" % [
				direction_label,
				_format_percent(record.get("score", 0.0)),
			],
			"%s · %s" % [
				date_text,
				_format_duration(int(record.get("ms", 0))),
			]
		);
		_secondary_list.add_child(row);


func _set_card(
	index: int,
	title: String,
	value: String,
	detail: String
) -> void:
	if index < 0 or index >= _cards.size():
		return;
	var card: StatsCard = _cards[index];
	card.set_title(title);
	card.setup_value(value, detail);
	card.visible = true;


func _clear_list(container: VBoxContainer) -> void:
	for child in container.get_children():
		container.remove_child(child);
		child.queue_free();


func _on_word_row_pressed(element_id: String) -> void:
	if element_id.is_empty():
		return;
	var parent_target: Dictionary = Global.progression_target.duplicate(true);
	Global.progression_back_target = parent_target;
	Global.progression_target = {
		"type": "word",
		"sheet_path": str(parent_target.get("sheet_path", "")),
		"element_id": element_id,
		"readonly": bool(parent_target.get("readonly", true)),
		"sheet_page": int(parent_target.get("sheet_page", 0)),
	};
	_load_current_target();


func _on_bt_retour_pressed() -> void:
	if not Global.progression_back_target.is_empty():
		var back_target: Dictionary = Global.progression_back_target.duplicate(true);
		Global.progression_back_target = {};
		Global.progression_target = back_target;
		_load_current_target();
		return;
	#
	var target: Dictionary = Global.progression_target;
	var return_scene: String = Global.progression_return_scene;
	if return_scene.is_empty():
		return_scene = "res://pages/menu_principal/MainMenu.tscn";
	if return_scene.ends_with("Fiche.tscn"):
		var sheet_path: String = str(target.get("sheet_path", ""));
		if not sheet_path.is_empty():
			Global.ouverture_fiche = sheet_path;
			Global.ouverture_fiche_readonly = bool(target.get("readonly", true));
			Global.ouverture_fiche_page = int(target.get("sheet_page", 0));
	elif return_scene.ends_with("Cours.tscn"):
		Global.course_return_path = str(target.get("course_path", ""));
	Global.progression_return_scene = "";
	get_tree().change_scene_to_file(return_scene);


func _format_percent(value: Variant) -> String:
	return "%d %%" % _percent(value);


func _percent(value: Variant) -> int:
	return int(round(clampf(float(value), 0.0, 1.0) * 100.0));


func _format_duration(milliseconds: int) -> String:
	var total_seconds: int = int(round(float(maxi(milliseconds, 0)) / 1000.0));
	var minutes: int = total_seconds / 60;
	var seconds: int = total_seconds % 60;
	if minutes > 0:
		return tr("%d min %d s") % [minutes, seconds];
	return tr("%d s") % seconds;


func _or_dash(value: String) -> String:
	if value.is_empty():
		return "—";
	return value;
