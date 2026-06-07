extends Node2D

var time := 0.0
var world_key := "dark_forest"
var palette := {}

func _ready() -> void:
	set_world_theme(world_key)

func set_world_theme(value: String) -> void:
	world_key = value
	palette = _palette_for_world(world_key)
	queue_redraw()

func _process(delta: float) -> void:
	time += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), palette["sky"], true)
	_draw_sky()
	_draw_horizon()
	_draw_water()
	_draw_world_decorations()
	_draw_foreground()
	_draw_start_dock()

func _palette_for_world(value: String) -> Dictionary:
	match value:
		"cave":
			return {"sky": Color("#1E2430"), "sun": Color("#78E8FF"), "hill_a": Color("#343845"), "hill_b": Color("#252A36"), "hill_c": Color("#4B5160"), "water": Color("#255F73"), "water_light": Color("#7FE7FF"), "grass": Color("#343845"), "grass_light": Color("#596071")}
		"meadow":
			return {"sky": Color("#95E8FF"), "sun": Color("#FFE66D"), "hill_a": Color("#B7EC78"), "hill_b": Color("#82DB67"), "hill_c": Color("#D6F58E"), "water": Color("#5AD1F5"), "water_light": Color("#D4FBFF"), "grass": Color("#68CD59"), "grass_light": Color("#88E374")}
		"hell":
			return {"sky": Color("#4B1E2A"), "sun": Color("#FFB347"), "hill_a": Color("#4B3030"), "hill_b": Color("#2E2528"), "hill_c": Color("#66352B"), "water": Color("#F05A28"), "water_light": Color("#FFD166"), "grass": Color("#3A2925"), "grass_light": Color("#6E3B2E")}
		"sky":
			return {"sky": Color("#BDEEFF"), "sun": Color("#FFF3A8"), "hill_a": Color("#FFFFFF"), "hill_b": Color("#EAF9FF"), "hill_c": Color("#FFF4C7"), "water": Color("#A7E8FF"), "water_light": Color("#FFFFFF"), "grass": Color("#DDF7FF"), "grass_light": Color("#FFFFFF")}
		"homecoming":
			return {"sky": Color("#FFC98B"), "sun": Color("#FFE18A"), "hill_a": Color("#F4B46D"), "hill_b": Color("#E9D17B"), "hill_c": Color("#A6D87D"), "water": Color("#6BCBEA"), "water_light": Color("#FFF0B8"), "grass": Color("#77C96B"), "grass_light": Color("#9EE483")}
	return {"sky": Color("#486B67"), "sun": Color("#D9F2B4"), "hill_a": Color("#2F5A45"), "hill_b": Color("#214436"), "hill_c": Color("#3D6B4B"), "water": Color("#3B8DA3"), "water_light": Color("#A8E1D0"), "grass": Color("#2F613F"), "grass_light": Color("#4D7D50")}

func _draw_sky() -> void:
	if world_key == "cave":
		draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 160)), Color("#111821"), true)
		return
	if world_key == "hell":
		for i in range(5):
			draw_circle(Vector2(160 + i * 250, 145 + sin(time + i) * 7), 36, Color(0.12, 0.08, 0.08, 0.34))
		return
	draw_circle(Vector2(108, 95), 42, palette["sun"])
	if world_key == "sky":
		_draw_rainbow(Vector2(820, 210))
	for cloud in [Vector2(245, 105), Vector2(930, 135), Vector2(610, 76)]:
		_draw_cloud(cloud, 1.0)

func _draw_horizon() -> void:
	if world_key == "cave":
		draw_polygon(PackedVector2Array([Vector2(0, 405), Vector2(120, 250), Vector2(260, 405), Vector2(390, 230), Vector2(520, 405), Vector2(720, 260), Vector2(900, 405), Vector2(1080, 235), Vector2(1280, 405)]), PackedColorArray([palette["hill_b"]]))
		return
	draw_circle(Vector2(240, 545), 280, palette["hill_a"])
	draw_circle(Vector2(730, 560), 320, palette["hill_b"])
	draw_circle(Vector2(1110, 550), 260, palette["hill_c"])

func _draw_water() -> void:
	draw_rect(Rect2(Vector2(0, 405), Vector2(1280, 225)), palette["water"], true)
	draw_rect(Rect2(Vector2(0, 405), Vector2(1280, 18)), palette["water_light"], true)
	for i in range(11):
		var y := 452 + (i % 3) * 34 + sin(time * 1.4 + i) * 4.0
		draw_arc(Vector2(50 + i * 128, y), 46, 0, PI, 24, palette["water_light"], 4)
		draw_arc(Vector2(112 + i * 128, y + 24), 36, 0, PI, 20, Color(1, 1, 1, 0.30), 3)

func _draw_world_decorations() -> void:
	match world_key:
		"cave":
			_draw_cave()
		"meadow":
			_draw_meadow()
		"hell":
			_draw_hell()
		"sky":
			_draw_sky_world()
		"homecoming":
			_draw_homecoming()
		_:
			_draw_dark_forest()

func _draw_foreground() -> void:
	draw_rect(Rect2(Vector2(0, 620), Vector2(1280, 100)), palette["grass"], true)
	for x in range(0, 1280, 58):
		draw_circle(Vector2(x, 620), 34, palette["grass_light"])

func _draw_dark_forest() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color(0.04, 0.08, 0.06, 0.18), true)
	for x in [110, 205, 1015, 1110, 1195]:
		draw_rect(Rect2(Vector2(x, 250), Vector2(42, 380)), Color("#4A2D21"), true)
		draw_circle(Vector2(x + 22, 245), 82, Color("#1F4F36"))
		draw_circle(Vector2(x - 22, 285), 64, Color("#2A6443"))
	for i in range(5):
		draw_arc(Vector2(220 + i * 180, 555), 80, PI, TAU, 24, Color(1, 1, 1, 0.10), 10)

func _draw_cave() -> void:
	for x in range(80, 1260, 145):
		draw_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 45, 0), Vector2(x + 20, 95)]), PackedColorArray([Color("#555B68")]))
		draw_polygon(PackedVector2Array([Vector2(x, 620), Vector2(x + 55, 620), Vector2(x + 28, 530)]), PackedColorArray([Color("#4C5261")]))
	for crystal in [Vector2(360, 520), Vector2(930, 520), Vector2(760, 350)]:
		draw_polygon(PackedVector2Array([crystal, crystal + Vector2(22, -54), crystal + Vector2(44, 0), crystal + Vector2(22, 26)]), PackedColorArray([Color("#78E8FF")]))

func _draw_meadow() -> void:
	for x in range(120, 1200, 125):
		draw_circle(Vector2(x, 590), 8, Color("#FF9BD2"))
		draw_circle(Vector2(x + 10, 584), 6, Color("#FFE66D"))
	for i in range(6):
		var p := Vector2(260 + i * 145, 190 + sin(time * 1.8 + i) * 12)
		draw_circle(p + Vector2(-8, 0), 8, Color("#FFD1F0"))
		draw_circle(p + Vector2(8, 0), 8, Color("#FFE9A8"))
		draw_line(p + Vector2(0, -4), p + Vector2(0, 8), Color("#5B3A1D"), 2)

func _draw_hell() -> void:
	for x in range(120, 1220, 220):
		draw_polygon(PackedVector2Array([Vector2(x, 620), Vector2(x + 70, 515), Vector2(x + 145, 620)]), PackedColorArray([Color("#231A1A")]))
		draw_circle(Vector2(x + 70, 548), 15 + sin(time * 3.0 + x) * 4, Color("#FFB347"))
	for i in range(8):
		draw_circle(Vector2(90 + i * 150, 470 + sin(time + i) * 8), 12, Color(1, 0.45, 0.1, 0.36))

func _draw_sky_world() -> void:
	for p in [Vector2(300, 520), Vector2(640, 470), Vector2(980, 535), Vector2(1110, 440)]:
		_draw_cloud(p, 1.25)
	for i in range(8):
		draw_circle(Vector2(130 + i * 145, 350 + sin(time + i) * 10), 5, Color("#FFEFA8"))

func _draw_homecoming() -> void:
	draw_string(ThemeDB.fallback_font, Vector2(850, 352), "DOM MAMY", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color("#5B3A1D"))
	for x in range(150, 1160, 105):
		draw_circle(Vector2(x, 592), 8, Color("#FFB3D9"))
		draw_circle(Vector2(x + 8, 586), 7, Color("#FFF099"))
	draw_rect(Rect2(Vector2(1010, 335), Vector2(120, 78)), Color("#FFD48A"), true)
	draw_polygon(PackedVector2Array([Vector2(990, 335), Vector2(1070, 270), Vector2(1150, 335)]), PackedColorArray([Color("#F26D52")]))

func _draw_start_dock() -> void:
	draw_rect(Rect2(Vector2(40, 374), Vector2(184, 38)), Color("#C98A4C"), true)
	draw_rect(Rect2(Vector2(40, 374), Vector2(184, 38)), Color("#7B4B2B"), false, 3)
	for x in range(50, 220, 34):
		draw_line(Vector2(x, 378), Vector2(x, 407), Color("#8B5A34"), 2)

func _draw_cloud(center: Vector2, scale_value: float) -> void:
	for offset in [Vector2(-42, 8), Vector2(-12, -8), Vector2(24, 0), Vector2(54, 10)]:
		draw_circle(center + offset * scale_value, 28 * scale_value, Color(1, 1, 1, 0.84))

func _draw_rainbow(center: Vector2) -> void:
	for i in range(5):
		draw_arc(center, 150 - i * 13, PI, TAU, 48, [Color("#FF6B6B"), Color("#FFD93D"), Color("#6BCB77"), Color("#4D96FF"), Color("#C77DFF")][i], 8)
