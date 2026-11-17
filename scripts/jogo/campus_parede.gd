extends RefCounted
## Revestimento superior da parede; reutiliza a arte do passa-pratos sem editar o PNG.
const Layout=preload("res://scripts/jogo/campus_layout.gd")
const TEXTURE="res://assets/gameplay/entrega/passa_pratos_topdown.png"
const TILE_REGION:=Rect2(120,246,380,96)
const WOOD_REGION:=Rect2(120,430,360,250)
const OUTLINE:=Color("233449")
const BLUE:=Color("3a6383")
const HIGHLIGHT:=Color("8ca4b0")
const GROUT:=Color("b7a382")
const WOOD_EDGE:=Color("b97735")

static func draw(c:CanvasItem,texture:Texture2D) -> void:
	if texture==null:return
	# As laterais e a base usam exatamente a área da colisão existente.
	var walls:Array[Rect2]=Layout.walls()
	for i in range(1,walls.size()):_wall(c,texture,walls[i],i)
	# Nenhum trecho de parede atravessa a abertura dos três passa-pratos.
	for segment in Layout.dispatch_wall_segments():_counter(c,texture,segment)
	# Arremates quadrados unem o balcão e o perímetro em planta.
	var counter:Rect2=Layout.dispatch_counter()
	for x in [counter.position.x, counter.end.x-12]:
		var cap:=Rect2(x,counter.position.y,12,16)
		c.draw_rect(cap,OUTLINE)
		c.draw_rect(cap.grow(-1),BLUE)
		c.draw_texture_rect_region(texture,cap.grow(-3),TILE_REGION)
	for x in [Layout.WORK.position.x,Layout.WORK.end.x-12]:
		var cap:=Rect2(x,Layout.WORK.end.y-12,12,12)
		c.draw_rect(cap,OUTLINE)
		c.draw_rect(cap.grow(-1),BLUE)
		c.draw_texture_rect_region(texture,cap.grow(-3),TILE_REGION)

static func _wall(c:CanvasItem,texture:Texture2D,r:Rect2,side:int) -> void:
	c.draw_rect(r,OUTLINE)
	c.draw_rect(r.grow(-1),BLUE)
	var top:=r.grow(-3)
	var vertical:bool=side!=1
	var length:float=top.size.y if vertical else top.size.x
	var offset:=0.0
	while offset<length:
		var span:float=minf(24,length-offset)
		var tile:=Rect2(top.position+Vector2(0,offset),Vector2(top.size.x,span)) if vertical else Rect2(top.position+Vector2(offset,0),Vector2(span,top.size.y))
		c.draw_texture_rect_region(texture,tile,TILE_REGION)
		if offset>0:
			if vertical:c.draw_line(tile.position,Vector2(tile.end.x,tile.position.y),GROUT,1)
			else:c.draw_line(tile.position,Vector2(tile.position.x,tile.end.y),GROUT,1)
		offset+=span
	# Lado interno com uma faixa de madeira, sem avançar no chão caminhável.
	var edge:Rect2
	if side==1:edge=Rect2(r.position+Vector2(2,1),Vector2(r.size.x-4,2))
	elif side==2:edge=Rect2(r.end.x-3,r.position.y,2,r.size.y)
	else:edge=Rect2(r.position+Vector2(1,0),Vector2(2,r.size.y))
	c.draw_rect(edge,WOOD_EDGE)

static func _counter(c:CanvasItem,texture:Texture2D,r:Rect2) -> void:
	c.draw_rect(r,OUTLINE)
	# Tampo contínuo, com a textura da própria madeira do asset.
	var wood:=Rect2(r.position+Vector2(1,15),Vector2(r.size.x-2,r.size.y-17))
	var offset:=0.0
	while offset<wood.size.x:
		var span:float=minf(48,wood.size.x-offset)
		c.draw_texture_rect_region(texture,Rect2(wood.position+Vector2(offset,0),Vector2(span,wood.size.y)),Rect2(WOOD_REGION.position,Vector2(WOOD_REGION.size.x*span/48,WOOD_REGION.size.y)))
		offset+=span
	var tile_top:=Rect2(r.position+Vector2(1,1),Vector2(r.size.x-2,12))
	offset=0
	while offset<tile_top.size.x:
		var span:float=minf(28,tile_top.size.x-offset)
		c.draw_texture_rect_region(texture,Rect2(tile_top.position+Vector2(offset,0),Vector2(span,tile_top.size.y)),Rect2(TILE_REGION.position,Vector2(TILE_REGION.size.x*span/28,TILE_REGION.size.y)))
		offset+=span
	c.draw_line(r.position+Vector2(1,14),Vector2(r.end.x-1,r.position.y+14),BLUE,3)
	c.draw_line(r.position+Vector2(1,12),Vector2(r.end.x-1,r.position.y+12),HIGHLIGHT,1)
	c.draw_line(Vector2(r.position.x+1,r.end.y-2),r.end-Vector2(1,2),WOOD_EDGE,1)
