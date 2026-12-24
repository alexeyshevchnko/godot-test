extends Control

const STAR_COUNT := 110

var _time := 0.0
var _stars: Array[Dictionary] = []


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20260804
	for i in range(STAR_COUNT):
		_stars.append({
			"pos": Vector2(rng.randf(), rng.randf()),
			"radius": rng.randf_range(0.6, 2.2),
			"alpha": rng.randf_range(0.25, 0.85),
			"speed": rng.randf_range(0.7, 2.4),
			"phase": rng.randf_range(0.0, TAU),
			"tint": rng.randf(),
		})


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw_nebula(center: Vector2, radius: float, tint: Color) -> void:
	var layers := 14
	for i in range(layers, 0, -1):
		var f := float(i) / float(layers)
		draw_circle(center, radius * f, Color(tint.r, tint.g, tint.b, 0.008 + 0.010 * (1.0 - f)))


func _draw() -> void:
	var s := size
	if s.x <= 0.0 or s.y <= 0.0:
		s = get_viewport_rect().size

	_draw_nebula(Vector2(s.x * 0.16, s.y * 0.8), 215.0, Color(0.38, 0.22, 0.85))
	_draw_nebula(Vector2(s.x * 0.86, s.y * 0.18), 185.0, Color(0.1, 0.55, 0.85))
	_draw_nebula(Vector2(s.x * 0.62, s.y * 0.92), 150.0, Color(0.85, 0.25, 0.65))

	for star in _stars:
		var base: Vector2 = star["pos"]
		var p := base * s
		var radius: float = star["radius"]
		var alpha: float = star["alpha"]
		var speed: float = star["speed"]
		var phase: float = star["phase"]
		var tint: float = star["tint"]
		var a := alpha * (0.6 + 0.4 * sin(_time * speed + phase))
		var col := Color(0.82, 0.9, 1.0, a)
		if tint > 0.86:
			col = Color(1.0, 0.75, 0.9, a)
		elif tint < 0.18:
			col = Color(0.65, 0.95, 1.0, a)
		draw_circle(p, radius, col)
		if radius > 1.8:
			draw_circle(p, radius * 3.0, Color(col.r, col.g, col.b, a * 0.12))