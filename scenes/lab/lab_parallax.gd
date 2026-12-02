extends Node2D
## Screen-space, camera-driven parallax. No collision or gameplay dependencies.
const ASSET_DIR := "res://parallax_background/"
const LAYERS := [
	"00_sky.png", "01_clouds.png", "02_mountains.png",
	"03_waterfall_valley.png", "04_forest_cliffs.png", "05_ancient_ruins.png",
	"06_crimson_foliage.png", "07_near_silhouettes.png"
]
const DEPTH := [0.0, 0.025, 0.05, 0.08, 0.12, 0.17, 0.23, 0.30]
var textures: Array[Texture2D] = []
var follow_camera: Camera2D

func configure(target: Camera2D) -> bool:
	follow_camera = target
	for file in LAYERS:
		var path := ASSET_DIR + str(file)
		if not ResourceLoader.exists(path, "Texture2D"):
			return false
		var tex := load(path) as Texture2D
		if tex == null:
			return false
		textures.append(tex)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return true

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if textures.size() != LAYERS.size() or not is_instance_valid(follow_camera):
		return
	var screen := get_viewport_rect().size
	if screen.x <= 0.0 or screen.y <= 0.0:
		return
	var view_center := follow_camera.get_screen_center_position()
	var zoom := follow_camera.zoom.x
	var source := textures[0].get_size()
	# The sky defines the composition canvas; cropped strips are bottom aligned.
	# Overscan keeps vertical camera motion and dynamic zoom inside the backdrop.
	var base_scale := maxf(screen.x / source.x, screen.y / source.y) * 1.20
	var scale_factor := base_scale * lerpf(1.0, clampf(zoom, 0.8, 1.1), 0.15)
	scale_factor = maxf(scale_factor, maxf(screen.x / source.x, screen.y / source.y) * 1.04)
	var tile_width := source.x * scale_factor
	var base_tile_width := source.x * base_scale
	var canvas_height := source.y * scale_factor
	var overscan_y := maxf(0.0, (canvas_height - screen.y) * 0.5)
	for i in range(textures.size()):
		var tex := textures[i]
		var depth: float = DEPTH[i]
		var tile_height := tex.get_height() * tile_width / float(tex.get_width())
		var vertical := clampf((view_center.y - 270.0) * depth * 0.08, -overscan_y, overscan_y)
		var y := (screen.y + canvas_height) * 0.5 - tile_height - vertical
		if i == 0:
			draw_texture_rect(tex, Rect2((screen.x - tile_width) * 0.5, y, tile_width, tile_height), false)
			continue
		var phase := fposmod(view_center.x * depth, base_tile_width) / base_tile_width
		# Keep the phase independent of dynamic zoom. Multiplying absolute world
		# position by zoom caused large apparent jumps far along the course.
		var x := -phase * tile_width - (tile_width - screen.x) * 0.5
		while x < screen.x:
			draw_texture_rect(tex, Rect2(x, y, tile_width, tile_height), false)
			x += tile_width
	# Maintain contrast between greybox platforms and detailed pixel art.
	draw_rect(Rect2(Vector2.ZERO, screen), Color(0.035, 0.055, 0.09, 0.25))
