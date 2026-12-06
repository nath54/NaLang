class_name I18nLib
extends RefCounted

# UI translations loaded from the generated .translation resources, with a
# fallback to the raw CSV for the editor and builds that include it.

const TRANSLATIONS_PATH: String = "res://res/i18n/ui.csv";
const TRANSLATION_RESOURCES: Array[String] = [
	"res://res/i18n/ui.fr.translation",
	"res://res/i18n/ui.en.translation",
	"res://res/i18n/ui.cn.translation",
	"res://res/i18n/ui.jp.translation",
	"res://res/i18n/ui.es.translation",
	"res://res/i18n/ui.de.translation",
	"res://res/i18n/ui.kr.translation",
];

static func load_translations() -> void:
	var loaded_translation: bool = false;
	for path in I18nLib.TRANSLATION_RESOURCES:
		if ResourceLoader.exists(path):
			var resource: Resource = load(path);
			if resource is Translation:
				TranslationServer.add_translation(resource);
				loaded_translation = true;
	if loaded_translation:
		return;
	#
	# Repli : lecture directe du CSV (éditeur, builds incluant le fichier brut).
	var f: FileAccess = FileAccess.open(I18nLib.TRANSLATIONS_PATH, FileAccess.READ);
	if f == null:
		push_error("I18nLib: impossible de lire " + I18nLib.TRANSLATIONS_PATH);
		return;
	#
	var header: PackedStringArray = f.get_csv_line();
	if header.size() < 2:
		f.close();
		return;
	#
	var translations: Array[Translation] = [];
	for i in range(1, header.size()):
		var t: Translation = Translation.new();
		t.locale = header[i];
		translations.append(t);
	#
	while not f.eof_reached():
		var line: PackedStringArray = f.get_csv_line();
		if line.size() < 2:
			continue;
		var key: String = line[0];
		for i in range(1, mini(line.size(), header.size())):
			translations[i - 1].add_message(key, line[i]);
	f.close();
	#
	for t in translations:
		TranslationServer.add_translation(t);
