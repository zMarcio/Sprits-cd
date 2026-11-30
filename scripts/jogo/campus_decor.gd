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

static func draw_doors(c:CanvasItem,font:Font,stage:int) -> void:
	var accents := [Color("72cbe1"),Color("84c68a"),Color("efa46d"),Color("ffd369")]
	var woods := [Color("956a4c"),Color("8a7548"),Color("a05c48"),Color("9d6657")]
	var accent:Color = accents[stage]
	var wood:Color = woods[stage]
	# A abertura escura recebe o aluno; moldura e letreiro variam com o local.
	box(c,Rect2(536,154,80,18),Color(0.08,0.14,0.20,0.45),4)
	box(c,Rect2(538,124,76,46),Color("153243"),7,accent)
	box(c,Rect2(546,130,60,36),Color("10232c"),3)
	box(c,Rect2(548,132,14,32),wood,2,accent)
	box(c,Rect2(590,132,14,32),wood,2,accent)
	box(c,Rect2(539,104,74,18),Color("0e2536"),9,accent)
	c.draw_string(font,Vector2(551,117),"ENTRADA",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("fff4d6"))
	# Saída alinhada ao vão real da parede e ao último ponto da rota.
	box(c,Rect2(1086,444,60,72),Color("153243"),7,accent)
	box(c,Rect2(1094,452,44,56),Color("10232c"),3)
	box(c,Rect2(1096,454,15,52),wood,2,accent)
	c.draw_circle(Vector2(1106,480),2.2,Color("fff4d6"))
	box(c,Rect2(1058,423,82,18),Color("0e2536"),9,accent)
	c.draw_string(font,Vector2(1068,436),"SAÍDA →",HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("fff4d6"))
	# Símbolos próprios: livros, folhas, azulejos e bandeirolas.
	match stage:
		0:
			for x in [565,574,583]:box(c,Rect2(x,139,6,17),accent,1)
			for y in [463,473,483]:box(c,Rect2(1116,y,7,8),accent,1)
		1:
			for center in [Vector2(574,147),Vector2(583,147),Vector2(1119,478)]:
				c.draw_circle(center,6,accent)
				c.draw_line(center,center+Vector2(4,-8),Color("e4efc5"),1.5)
		2:
			for center in [Vector2(575,147),Vector2(584,147),Vector2(1119,480)]:
				c.draw_colored_polygon(PackedVector2Array([center+Vector2(0,-7),center+Vector2(7,0),center+Vector2(0,7),center+Vector2(-7,0)]),accent)
		3:
			for x in [566,576,586,1116,1126]:
				var y:=139 if x<1000 else 466
				c.draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+8,y),Vector2(x+4,y+11)]),accent)

static func plant(c:CanvasItem,r:Rect2,flowers:bool=false) -> void:
	var center:=r.get_center()
	c.draw_circle(center+Vector2(3,4),r.size.x*.43,Color(0,0,0,.18))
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
		box(c,Rect2(at+Vector2(3,5),r.size),Color(0,0,0,.18))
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
			c.draw_circle(center+Vector2(3,5),r.size.x*.5,Color(0,0,0,.18))
			c.draw_circle(center,r.size.x*.5,Color("4c7752"))
			for i in 8:
				var p:=center+Vector2.from_angle(i*TAU/8)*28
				c.draw_circle(p,22,Color("739758") if i%2 else Color("628d55"))
			c.draw_circle(center,27,Color("85a968"))
		"court":
			box(c,r.grow(6),Color("c47851"),10,Color("8e5336"))
			box(c,r,Color("3b7fae"),8)
			for x in [at.x+10,r.end.x-44]:box(c,Rect2(x,center.y-30,34,60),Color("d98a4c"),2)
			c.draw_rect(r.grow(-9),Color("f4f3de"),false,2)
			c.draw_line(Vector2(center.x,at.y+9),Vector2(center.x,r.end.y-9),Color("f4f3de"),2)
			c.draw_arc(center,24,0,TAU,36,Color("f4f3de"),2)
			for x in [at.x+10,r.end.x-44]:c.draw_rect(Rect2(x,center.y-30,34,60),Color("f4f3de"),false,2)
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
			box(c,r,Color("9e6345"),7,Color("704531"))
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
				var frame:=Rect2(at+Vector2(7,8+i*44),Vector2(r.size.x-14,36))
				box(c,frame,Color("bf8b60"),2)
				var p:=frame.get_center()
				for j in 12:
					var tip:=p+Vector2.from_angle(j*TAU/12)*11
					c.draw_circle(tip,4,Color("f2deb3"),false,1)
					c.draw_line(p,tip,Color("f2deb3"),1)
				c.draw_arc(p,15,0,TAU,32,Color("f2deb3"),1)
		"stall":
			box(c,r,Color("b58c5c"),5,edge)
			box(c,Rect2(at+Vector2(5,5),Vector2(r.size.x-10,24)),Color("d1b27b"),3)
			for j in 7:
				var stripe:=r.size.x/7
				box(c,Rect2(at+Vector2(j*stripe,0),Vector2(stripe,18)),Color("5f9145") if j%2 else Color("efeacb"),3)
			box(c,Rect2(at+Vector2(7,34),Vector2(r.size.x-14,r.size.y-40)),Color("568244"),3)
			for j in 5:c.draw_circle(at+Vector2(18+j*13,27),5,Color("edbf5d") if j%2 else Color("a4b35b"))
			box(c,Rect2(at+Vector2(r.size.x-34,20),Vector2(15,18)),Color("e1c68a"),3)
			c.draw_line(at+Vector2(r.size.x-26,24),at+Vector2(r.size.x-26,32),Color("dc9754"),3)

static func floor_pattern(c:CanvasItem,r:Rect2,theme:Dictionary,index:int) -> void:
	var line:=Color(theme.tile)
	var base:=Color(theme.floor)
	if index==0:
		# Biblioteca Central: parquet de madeira quente + tapete azul institucional da Unifor.
		for x in range(int(r.position.x),int(r.end.x),32):
			for y in range(int(r.position.y),int(r.end.y)-28,32):
				var alt:=((x/32)+(y/32))%2==0
				c.draw_rect(Rect2(x,y,31,31),base.lightened(0.04) if alt else base.darkened(0.03))
				c.draw_rect(Rect2(x,y,31,31),line,false,1)
		var rug:=Rect2(356,396,440,118)
		box(c,rug,Color("1c4973"),8,Color("d9b464"))
		c.draw_rect(rug.grow(-6),Color("4c8db5"),false,1.5)
	elif index==1:
		# Parque Esportivo: lajotas de pedra de parque com faixa de grama periférica e passarela.
		box(c,r,Color("73996b"),4)
		var plaza:=r.grow(-8)
		box(c,plaza,base,4,Color("889e81"))
		for row in range(0,int(plaza.size.y)-18,24):
			c.draw_line(plaza.position+Vector2(0,row),Vector2(plaza.end.x,plaza.position.y+row),line,1)
			for col in range(0,int(plaza.size.x)-32,48):
				var x:=plaza.position.x+col+(24 if (row/24)%2==1 else 0)
				if (col/48+row/24)%3==0:
					c.draw_rect(Rect2(x+1,plaza.position.y+row+1,46,22),base.lightened(0.05))
				c.draw_line(Vector2(x,plaza.position.y+row),Vector2(x,plaza.position.y+row+24),line,1)
		var runner:=Rect2(348,412,456,88)
		box(c,runner,Color("aebaa4"),6,Color("8d9c84"))
	elif index==2:
		# Espaço Cultural: terracota artesanal em losangos + passadeira cultural em ameixa e ocre.
		for row in range(0,int(r.size.y)-24,20):
			for col in range(0,int(r.size.x)-32,30):
				var at:=r.position+Vector2(col+(15 if row%40 else 0),row)
				var diamond:=PackedVector2Array([at+Vector2(0,10),at+Vector2(10,0),at+Vector2(28,18),at+Vector2(18,28)])
				c.draw_colored_polygon(diamond,base.lightened(0.04) if (row+col)%3==0 else base.darkened(0.03))
				c.draw_polyline(diamond,line,1)
		var tapestry:=Rect2(362,400,428,112)
		box(c,tapestry,Color("593447"),8,Color("f2be72"))
		c.draw_rect(tapestry.grow(-6),Color("d98c72"),false,1.5)
	else:
		# Festival (Praça de Convivência): calçamento de praça intertravado com medalhão central.
		for row in range(0,int(r.size.y)-18,20):
			c.draw_line(r.position+Vector2(0,row),Vector2(r.end.x,r.position.y+row),line,1)
			for col in range(0,int(r.size.x)-32,40):
				var x:=r.position.x+col+(20 if row%40 else 0)
				if (col/40+row/20)%2==0:
					c.draw_rect(Rect2(x+1,r.position.y+row+1,38,18),base.lightened(0.04))
				c.draw_line(Vector2(x,r.position.y+row),Vector2(x,r.position.y+row+20),line,1)
		var center:=Vector2(576,456)
		c.draw_circle(center,86,Color(base.darkened(0.08),0.55),true,-1.0,true)
		c.draw_arc(center,86,0,TAU,48,Color("d9b464",0.75),2.0,true)
		c.draw_arc(center,68,0,TAU,48,Color("527d76",0.55),1.5,true)
