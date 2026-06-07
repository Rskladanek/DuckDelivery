extends Node

var current_language: String = "en"

var languages: Dictionary = {
	"en": "English",
	"pl": "Polski",
	"de": "Deutsch",
	"es": "Español",
	"zh": "中文"
}

var translations: Dictionary = {
	"en": {
		"game_title": "DUCK DELIVERY",
		"play": "PLAY",
		"level_select": "LEVEL SELECT",
		"settings": "SETTINGS",
		"quit": "QUIT",
		"back": "BACK",
		"language": "LANGUAGE",
		"main_menu": "MAIN MENU",
		"pause": "PAUSE",
		"resume": "RESUME",
		"reset_level": "RESET LEVEL",
		"choose_level": "CHOOSE LEVEL",
		"start": "START",
		"stop": "STOP",
		"ducklings": "Ducklings",
		"stars": "Stars",
		"level_complete": "LEVEL COMPLETE",
		"saved": "Saved",
		"rating": "Rating"
	},
	"pl": {
		"game_title": "DUCK DELIVERY",
		"play": "GRAJ",
		"level_select": "WYBÓR POZIOMU",
		"settings": "USTAWIENIA",
		"quit": "WYJDŹ",
		"back": "POWRÓT",
		"language": "JĘZYK",
		"main_menu": "MENU GŁÓWNE",
		"pause": "PAUZA",
		"resume": "WZNÓW",
		"reset_level": "RESET POZIOMU",
		"choose_level": "WYBIERZ POZIOM",
		"start": "START",
		"stop": "STOP",
		"ducklings": "Kaczuszki",
		"stars": "Gwiazdki",
		"level_complete": "POZIOM UKOŃCZONY",
		"saved": "Uratowano",
		"rating": "Ocena"
	},
	"de": {
		"game_title": "DUCK DELIVERY",
		"play": "SPIELEN",
		"level_select": "LEVELAUSWAHL",
		"settings": "EINSTELLUNGEN",
		"quit": "BEENDEN",
		"back": "ZURÜCK",
		"language": "SPRACHE",
		"main_menu": "HAUPTMENÜ",
		"pause": "PAUSE",
		"resume": "FORTSETZEN",
		"reset_level": "LEVEL NEU STARTEN",
		"choose_level": "LEVEL WÄHLEN",
		"start": "START",
		"stop": "STOPP",
		"ducklings": "Entchen",
		"stars": "Sterne",
		"level_complete": "LEVEL GESCHAFFT",
		"saved": "Gerettet",
		"rating": "Bewertung"
	},
	"es": {
		"game_title": "DUCK DELIVERY",
		"play": "JUGAR",
		"level_select": "SELECCIÓN DE NIVEL",
		"settings": "AJUSTES",
		"quit": "SALIR",
		"back": "VOLVER",
		"language": "IDIOMA",
		"main_menu": "MENÚ PRINCIPAL",
		"pause": "PAUSA",
		"resume": "CONTINUAR",
		"reset_level": "REINICIAR NIVEL",
		"choose_level": "ELEGIR NIVEL",
		"start": "INICIAR",
		"stop": "DETENER",
		"ducklings": "Patitos",
		"stars": "Estrellas",
		"level_complete": "NIVEL COMPLETADO",
		"saved": "Salvados",
		"rating": "Puntuación"
	},
	"zh": {
		"game_title": "DUCK DELIVERY",
		"play": "开始",
		"level_select": "选择关卡",
		"settings": "设置",
		"quit": "退出",
		"back": "返回",
		"language": "语言",
		"main_menu": "主菜单",
		"pause": "暂停",
		"resume": "继续",
		"reset_level": "重置关卡",
		"choose_level": "选择关卡",
		"start": "开始",
		"stop": "停止",
		"ducklings": "小鸭",
		"stars": "星星",
		"level_complete": "关卡完成",
		"saved": "已救",
		"rating": "评分"
	}
}

func _ready() -> void:
	var game_state: Node = get_node_or_null("/root/GameState")
	if game_state != null:
		var saved_language: String = str(game_state.get("selected_language"))
		if languages.has(saved_language):
			current_language = saved_language

func set_language(lang_code: String) -> void:
	if not languages.has(lang_code):
		return

	current_language = lang_code
	var game_state: Node = get_node_or_null("/root/GameState")
	if game_state != null:
		game_state.set("selected_language", lang_code)

func get_language() -> String:
	return current_language

func tr_key(key: String) -> String:
	if translations.has(current_language):
		var lang_dict: Dictionary = translations[current_language] as Dictionary
		if lang_dict.has(key):
			return str(lang_dict[key])

	if translations.has("en"):
		var en_dict: Dictionary = translations["en"] as Dictionary
		if en_dict.has(key):
			return str(en_dict[key])

	return key
