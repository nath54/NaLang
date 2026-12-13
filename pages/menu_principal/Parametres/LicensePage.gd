extends Control

const WIKDICT_LICENSE_PATH: String = "res://res/licenses/CC-BY-SA-4.0.txt"
const LEIPZIG_LICENSE_PATH: String = "res://res/licenses/CC-BY-4.0.txt"
const NALANG_MIT_LICENSE: String = """MIT License

Copyright (c) 2026 Nathan Cerisara

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
"""


func _ready() -> void:
	%BackLabel.text = tr("Back")
	%TitleLabel.text = tr("Licenses and attribution")
	%LicenseText.meta_clicked.connect(_on_meta_clicked)
	%LicenseText.text = _build_license_text()


func _build_license_text() -> String:
	var wikdict_license_text: String = ""
	if FileAccess.file_exists(WIKDICT_LICENSE_PATH):
		wikdict_license_text = FileAccess.get_file_as_string(WIKDICT_LICENSE_PATH)
	var leipzig_license_text: String = ""
	if FileAccess.file_exists(LEIPZIG_LICENSE_PATH):
		leipzig_license_text = FileAccess.get_file_as_string(LEIPZIG_LICENSE_PATH)

	var intro: String = ""
	if Global.ui_locale == "fr":
		intro = """[center][b]Licences et attributions[/b][/center]

NaLang est distribué sous licence MIT. Le code de l'application et les données
lexicales tierces sont des œuvres séparées. NaLang utilise Godot Engine, également
distribué sous licence MIT.

[center][b]Données du dictionnaire WikDict[/b][/center]

Les fichiers de dictionnaire WikDict utilisés par NaLang proviennent de
Wiktionary, via DBnary et WikDict. Ils sont distribués sous licence
[url=https://creativecommons.org/licenses/by-sa/4.0/]Creative Commons
Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)[/url].

Attribution : « Données du dictionnaire issues des contributeurs de Wiktionary,
extraites via DBnary et distribuées par WikDict, sous licence CC BY-SA 4.0. »

Toute version modifiée de la base lexicale doit rester sous CC BY-SA 4.0.
Le code de NaLang reste sous licence MIT.

Source : [url=https://www.wikdict.com/]wikdict.com[/url]

[center][b]Données de fréquence Leipzig[/b][/center]

Les niveaux de fréquence des dictionnaires sont calculés à partir de la
Leipzig Corpora Collection (Universität Leipzig), distribuée sous licence
[url=https://creativecommons.org/licenses/by/4.0/]Creative Commons
Attribution 4.0 International (CC BY 4.0)[/url].

Attribution : « Leipzig Corpora Collection, Universität Leipzig, CC BY 4.0. »
"""
	else:
		intro = """[center][b]Licenses and attribution[/b][/center]

NaLang is distributed under the MIT License. The application code and the
third-party lexical data are separate works. NaLang uses Godot Engine, which is
also distributed under the MIT License.

[center][b]WikDict dictionary data[/b][/center]

The WikDict dictionary files used by NaLang are derived from Wiktionary,
via DBnary and WikDict. They are distributed under the
[url=https://creativecommons.org/licenses/by-sa/4.0/]Creative Commons
Attribution-ShareAlike 4.0 International License (CC BY-SA 4.0)[/url].

Attribution: “Dictionary data from Wiktionary contributors, extracted via
DBnary and distributed by WikDict, is licensed under CC BY-SA 4.0.”

Any modified version of the lexical database must remain under CC BY-SA 4.0.
The NaLang application code remains under the MIT License.

Source: [url=https://www.wikdict.com/]wikdict.com[/url]

[center][b]Leipzig frequency data[/b][/center]

The dictionary frequency levels are computed from the Leipzig Corpora
Collection (Universität Leipzig), distributed under the
[url=https://creativecommons.org/licenses/by/4.0/]Creative Commons
Attribution 4.0 International License (CC BY 4.0)[/url].

Attribution: “Leipzig Corpora Collection, Universität Leipzig, CC BY 4.0.”
"""

	var app_license: String = "\n\n[center][b]NaLang — MIT License[/b][/center]\n\n" + NALANG_MIT_LICENSE

	var full_licenses: String = ""
	if wikdict_license_text.is_empty():
		full_licenses += "\n\n" + tr("The full license text could not be loaded.")
	else:
		full_licenses += (
			"\n\n[center][b]CC BY-SA 4.0 — full license text[/b][/center]\n\n"
			+ wikdict_license_text
		)
	if not leipzig_license_text.is_empty():
		full_licenses += (
			"\n\n[center][b]CC BY 4.0 — full license text[/b][/center]\n\n"
			+ leipzig_license_text
		)

	return intro + app_license + full_licenses


func _on_meta_clicked(meta: Variant) -> void:
	var url: String = str(meta)
	if url.begins_with("http://") or url.begins_with("https://"):
		OS.shell_open(url)


func _on_bt_back_pressed() -> void:
	get_tree().change_scene_to_file("res://pages/menu_principal/Parametres/MainSettings.tscn")
