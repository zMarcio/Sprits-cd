extends RefCounted
## Desenho em planta. As áreas sólidas vêm da mesma planta usada pela física.
static func box(c:CanvasItem,r:Rect2,color:Color,radius:int=6,border:Color=Color.TRANSPARENT) -> void:
	var s:=StyleBoxFlat.new()
	s.bg_color=color
	s.set_corner_radius_all(radius)
	if border.a>0:
		s.border_color=border
		s.set_border_width_all(2)
	c.draw_style_box(s,r)
static func plant(c:CanvasItem,r:Rect2,flowers:bool=false) -> void:
	var center:=r.get_center()
	c.draw_circle(center+Vector2(3,4),r.size.x*.43,Color(0,0,0,.15))
	c.draw_circle(center,r.size.x*.37,Color("ac7052"))
	for i in 7:
		var direction:=Vector2.from_angle(i*TAU/7)
		c.draw_colored_polygon(PackedVector2Array([center,center+direction*r.size.x*.5+direction.orthogonal()*5,center+direction*r.size.x*.53,center+direction*r.size.x*.32-direction.orthogonal()*6]),Color("4f8561") if i%2 else Color("70a16c"))
		if flowers and i%2:c.draw_circle(center+direction*r.size.x*.3,4,Color("e3a45f"))
static func draw_prop(c:CanvasItem,prop:Dictionary,theme:Dictionary) -> void:
	var r:Rect2=prop.rect
	var at:=r.position
	var center:=r.get_center()
	var wood:=Color("bb875a")
	var edge:=Color("775c47")
	if prop.solid and prop.kind not in ["plant","flowers","tree"]:
		box(c,Rect2(at+Vector2(3,5),r.size),Color(0,0,0,.15))
	match prop.kind:
		"shelf":
			box(c,r,wood,4,edge)
			for row in 3:
				box(c,Rect2(at+Vector2(6,6+row*28),Vector2(r.size.x-12,22)),Color("6b5140"),2)
				for j in 10:
					var colors:=[Color("557d97"),Color("e3ba66"),Color("af645d"),Color("7d9664")]
					box(c,Rect2(at+Vector2(9+j*9,8+row*28),Vector2(7,18)),colors[(j+row)%4],1)
					c.draw_line(at+Vector2(10+j*9,11+row*28),at+Vector2(14+j*9,11+row*28),Color("eedbb5"),1)
		"reading":
			box(c,r,Color("ceaa78"),8,edge)
			box(c,Rect2(center-Vector2(24,16),Vector2(48,32)),Color("fbefd2"),3)
			c.draw_line(center+Vector2(0,-15),center+Vector2(0,15),Color("b9a281"),2)
			for row in 4:
				for side in [-1,1]:c.draw_line(center+Vector2(side*5,-10+row*6),center+Vector2(side*19,-10+row*6),Color("b9a281"),1)
		"plant","flowers":plant(c,r,prop.kind=="flowers")
		"tree":
			c.draw_circle(center+Vector2(3,5),r.size.x*.5,Color(0,0,0,.15))
			c.draw_circle(center,r.size.x*.5,Color("4c7752"))
			for i in 8:
				var p:=center+Vector2.from_angle(i*TAU/8)*28
				c.draw_circle(p,22,Color("739758") if i%2 else Color("628d55"))
			c.draw_circle(center,27,Color("85a968"))
		"court":
			box(c,r,Color("638b91"),8)
			c.draw_rect(r.grow(-9),Color("e3e5bd"),false,2)
			c.draw_line(Vector2(center.x,at.y+9),Vector2(center.x,r.end.y-9),Color("e3e5bd"),2)
			c.draw_arc(center,24,0,TAU,36,Color("e3e5bd"),2)
			for x in [at.x+10,r.end.x-44]:c.draw_rect(Rect2(x,center.y-30,34,60),Color("e3e5bd"),false,2)
		"bench":
			box(c,r,edge,5)
			var vertical:=r.size.y>r.size.x
			for j in 3:
				var p:=at+Vector2(4+j*12,4) if vertical else at+Vector2(4,4+j*8)
				box(c,Rect2(p,Vector2(9,r.size.y-8) if vertical else Vector2(r.size.x-8,6)),wood,2)
		"water":
			box(c,r,Color("f1e9d4"),5,Color("608c97"))
			c.draw_circle(center-Vector2(0,4),11,Color("81b4ca"))
			c.draw_arc(center-Vector2(0,4),7,0,TAU,20,Color("bde0db"),2)
			box(c,Rect2(center+Vector2(-5,9),Vector2(10,5)),Color("526f7a"),2)
		"balls":
			box(c,r,Color("a3825e"),5,edge)
			for offset in [Vector2(-9,-8),Vector2(9,-7),Vector2(0,9)]:
				c.draw_circle(center+offset,10,Color("dc9952"))
				c.draw_arc(center+offset,7,0,TAU,16,edge,1)
				c.draw_line(center+offset-Vector2(9,0),center+offset+Vector2(9,0),edge,1)
		"stage":
			box(c,r,Color("a76e50"),7,Color("8d604a"))
			for x in range(int(at.x)+10,int(r.end.x),16):c.draw_line(Vector2(x,at.y+4),Vector2(x,r.end.y-4),Color("bd8762"),1)
		"instruments":
			box(c,r,wood,5,edge)
			box(c,Rect2(at+Vector2(10,6),Vector2(52,32)),Color("a55243"),4)
			for j in 8:c.draw_line(at+Vector2(15+j*5,9),at+Vector2(15+j*5,35),Color("e6c98b"),2)
			c.draw_circle(at+Vector2(100,22),17,Color("ddb675"))
			c.draw_arc(at+Vector2(100,22),15,0,TAU,24,edge,2)
			c.draw_line(at+Vector2(132,8),at+Vector2(145,36),Color("f0d6a2"),3)
		"cordel":
			box(c,r,edge,3)
			c.draw_line(at+Vector2(5,8),at+Vector2(r.size.x-5,8),Color("e6cb98"),2)
			for i in 5:
				var page:=Rect2(at+Vector2(9+i*31,8),Vector2(25,24))
				box(c,page,Color("f5e3b8"),1)
				c.draw_circle(page.get_center(),6,Color("4b554e"))
				c.draw_line(page.position+Vector2(5,19),page.position+Vector2(20,19),edge,1)
		"exhibition":
			box(c,r,Color("9a6c50"),5,edge)
			for i in 3:
				var frame:=Rect2(at+Vector2(9,8+i*44),Vector2(r.size.x-18,36))
				box(c,frame,Color("edcf95"),2)
				c.draw_colored_polygon(PackedVector2Array([frame.position+Vector2(5,30),frame.position+Vector2(25,5),frame.position+Vector2(58,30)]),Color("627a6d"))
				c.draw_circle(frame.position+Vector2(49,10),5,Color("cc8552"))
