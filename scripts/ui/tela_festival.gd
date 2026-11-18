extends RefCounted
## A arte ocupa o espaço disponível. As coordenadas da fase usam uma área central de referência.
const SIZE := Vector2(1152, 720)

static func design_area(viewport: Vector2, scale_factor := 1.0) -> Rect2:
	var extent := viewport / scale_factor
	return Rect2((SIZE - extent) * 0.5, extent)

static func draw_cover(canvas: CanvasItem, texture: Texture2D, rect: Rect2) -> void:
	if texture == null:
		return
	var original := texture.get_size()
	var fit := maxf(rect.size.x / original.x, rect.size.y / original.y)
	var portion := rect.size / fit
	var source := Rect2((original - portion) * 0.5, portion)
	canvas.draw_texture_rect_region(texture, rect, source)
