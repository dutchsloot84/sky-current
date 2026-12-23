extends RefCounted

# Called from the arena's draw pass.
static func object_sprite(canvas: CanvasItem, objects: Texture2D, cell: Vector2, dest: Rect2, tint: Color = Color.WHITE) -> void:
	var half = objects.get_size() / 2.0
	canvas.draw_texture_rect_region(objects, dest, Rect2(cell * half, half), tint)

static func tumble_enemy(canvas: CanvasItem, enemy_sheet: Texture2D, at: Vector2, elapsed: float) -> void:
	var view_scale = canvas.get_viewport_rect().size / Vector2(960, 540)
	canvas.draw_set_transform(at * view_scale, elapsed * 8.0, view_scale)
	var half = enemy_sheet.get_size() / 2.0
	canvas.draw_texture_rect_region(enemy_sheet, Rect2(-32, -30, 64, 64), Rect2(Vector2.ZERO, half))
	canvas.draw_set_transform(Vector2.ZERO, 0.0, view_scale)
