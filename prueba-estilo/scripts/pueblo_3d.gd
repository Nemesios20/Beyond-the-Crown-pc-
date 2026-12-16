## El mismo pueblo en 3D. Sirve para dos estilos:
##  - "pixel": texturas pixeladas de Anokolisa, árboles y personas dibujados (como la imagen de Godot).
##  - "ps2": figuras de pocos polígonos, texturas borrosas, luz por vértice y niebla rosada.
extends Node3D

const VELOCIDAD := 4.7
const ARBOLES := [Vector2(3, 2), Vector2(83, 2), Vector2(3, 130), Vector2(83, 130)]
const COLOR_ARBOL := [Color("#5f9e2f"), Color("#b5a42a"), Color("#c4602a"), Color("#c98a26")]
const MUROS := {"casa_madera": ["blanco", "madera"], "casa_verde": ["blanco", "verde"], "casa_ladrillo": ["ladrillo", "madera"], "casa_troncos": ["troncos", "verde"]}

var ps2 := false
var heroe: CharacterBody3D
var figura: Node3D            # el dibujo (pixel) o el muñeco de bloques (ps2) del héroe
var mirando := "abajo"
var camara: Camera3D
var gente: Array = []
var texto: Label
var hablando := false
var luz_fuego: OmniLight3D
var t := 0.0

func _ready() -> void:
	ps2 = Comun.estilo_3d == "ps2"
	var d := Comun.datos()
	_ambiente()
	# suelo del pueblo y un césped grande alrededor
	var suelo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(d.ancho, d.alto)
	if ps2:
		plano.subdivide_width = 47; plano.subdivide_depth = 33
	suelo.mesh = plano
	suelo.position = Vector3(d.ancho / 2.0, 0, d.alto / 2.0)
	suelo.material_override = _mat("res://arte/texturas/ps2_suelo.png" if ps2 else "res://arte/suelo.png", false)
	add_child(suelo)
	var afuera := MeshInstance3D.new()
	var grande := PlaneMesh.new()
	grande.size = Vector2(220, 220)
	afuera.mesh = grande
	afuera.position = Vector3(d.ancho / 2.0, -0.02, d.alto / 2.0)
	var verde := StandardMaterial3D.new()
	verde.albedo_color = Color("#2f6b26") if not ps2 else Color("#4f8a3a")
	afuera.material_override = verde
	add_child(afuera)
	for c in d.casas:
		_casa(c)
	for a in d.arboles:
		_arbol(Vector3(a.x, 0, a.y), int(a.v))
	for r in d.rocas:
		_roca(Vector3(r.x, 0, r.y), int(r.v))
	_hoguera(Vector3(d.hoguera.x, 0, d.hoguera.y))
	for g in d.gente:
		var n := _persona(g.tipo)
		n.position = Vector3(g.x, 0, g.y)
		add_child(n)
		_choque(n.position + Vector3(0, 0.8, 0), Vector3(0.8, 1.6, 0.6))
		gente.append([n, g.texto])
	# bordes del mapa
	_choque(Vector3(d.ancho / 2.0, 1, -0.5), Vector3(d.ancho, 2, 1))
	_choque(Vector3(d.ancho / 2.0, 1, d.alto + 0.5), Vector3(d.ancho, 2, 1))
	_choque(Vector3(-0.5, 1, d.alto / 2.0), Vector3(1, 2, d.alto))
	_choque(Vector3(d.ancho + 0.5, 1, d.alto / 2.0), Vector3(1, 2, d.alto))
	# el héroe
	heroe = CharacterBody3D.new()
	heroe.position = Vector3(d.inicio.x, 0, d.inicio.y)
	var forma := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.35; capsula.height = 1.4
	forma.shape = capsula
	forma.position.y = 0.7
	heroe.add_child(forma)
	figura = _persona("heroe")
	heroe.add_child(figura)
	add_child(heroe)
	camara = Camera3D.new()
	camara.fov = 52 if ps2 else 38
	add_child(camara)
	_mover_camara(1.0)
	texto = Comun.interfaz(self, "Estilo PS2" if ps2 else "Estilo 3D pixelado")

## Cielo, luz del sol, niebla y colores de cada estilo.
func _ambiente() -> void:
	var env := Environment.new()
	var cielo := ProceduralSkyMaterial.new()
	if ps2:
		cielo.sky_top_color = Color("#5b3c8f"); cielo.sky_horizon_color = Color("#f0a6c8")
		cielo.ground_horizon_color = Color("#e3a0c2"); cielo.ground_bottom_color = Color("#6a4a7a")
	else:
		cielo.sky_top_color = Color("#3f7fd0"); cielo.sky_horizon_color = Color("#bfe2f2")
		cielo.ground_horizon_color = Color("#9fc6a0"); cielo.ground_bottom_color = Color("#2f6b26")
	var sky := Sky.new()
	sky.sky_material = cielo
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR if ps2 else Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_color = Color("#b9a9cf")
	env.ambient_light_energy = 0.7 if ps2 else 0.45
	if ps2:
		env.fog_enabled = true
		env.fog_light_color = Color("#e7a9cc")
		env.fog_density = 0.016
		env.fog_sky_affect = 0.5
	else:
		env.glow_enabled = true
		env.glow_intensity = 0.35
		env.glow_hdr_threshold = 0.9
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52, -30, 0)
	sol.light_color = Color("#fff0e8") if ps2 else Color("#fff1d6")
	sol.light_energy = 1.0 if ps2 else 0.85
	sol.shadow_enabled = not ps2
	sol.directional_shadow_max_distance = 40
	add_child(sol)

## Material con textura. En "pixel" se ve cada píxel; en "ps2" se ve borroso y la luz se calcula por vértice.
func _mat(ruta: String, repetir: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(ruta)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if ps2 else BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.texture_repeat = repetir
	if ps2:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	return m

func _color(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if ps2:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	return m

## Una casa: muros, frontones, techo a dos aguas, puerta y ventanas.
func _casa(c: Dictionary) -> void:
	var ancho := 8.0; var fondo := 6.0; var alto := 3.5; var pico := 2.4
	var tipo: Array = MUROS[c.modelo]
	var pre := "ps2_" if ps2 else ""
	var mat_muro := _mat("res://arte/texturas/%smuro_%s.png" % [pre, tipo[0]], true)
	var mat_techo := _mat("res://arte/texturas/%stecho_%s.png" % [pre, tipo[1]], true)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x0 := -ancho / 2; var x1 := ancho / 2; var z0 := -fondo; var z1 := 0.0
	# cada muro: u = metros / 6 (la textura mide 6 m de ancho), v = altura / 3,5
	_cara(st, [Vector3(x0, 0, z1), Vector3(x1, 0, z1), Vector3(x1, alto, z1), Vector3(x0, alto, z1)], ancho / 6.0)
	_cara(st, [Vector3(x1, 0, z0), Vector3(x0, 0, z0), Vector3(x0, alto, z0), Vector3(x1, alto, z0)], ancho / 6.0)
	_cara(st, [Vector3(x0, 0, z0), Vector3(x0, 0, z1), Vector3(x0, alto, z1), Vector3(x0, alto, z0)], fondo / 6.0)
	_cara(st, [Vector3(x1, 0, z1), Vector3(x1, 0, z0), Vector3(x1, alto, z0), Vector3(x1, alto, z1)], fondo / 6.0)
	# frontones (los triángulos bajo el techo), con la parte clara del muro
	for z in [z1, z0]:
		var a := Vector3(x0, alto, z); var b := Vector3(x1, alto, z); var p := Vector3(0, alto + pico, z)
		if z == z0:
			var tmp := a; a = b; b = tmp
		for v in [[a, Vector2(0, 0.25)], [p, Vector2(ancho / 12.0, 0.05)], [b, Vector2(ancho / 6.0, 0.25)]]:
			st.set_uv(v[1]); st.add_vertex(v[0])
	st.generate_normals()
	var muros := st.commit()
	var techo := SurfaceTool.new()
	techo.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vuelo := 0.45
	var cima_a := Vector3(0, alto + pico, z1 + vuelo); var cima_b := Vector3(0, alto + pico, z0 - vuelo)
	for lado in [-1.0, 1.0]:
		var alero_a := Vector3(lado * (x1 + vuelo), alto - 0.25, z1 + vuelo)
		var alero_b := Vector3(lado * (x1 + vuelo), alto - 0.25, z0 - vuelo)
		var largo := cima_a.distance_to(alero_a) / 2.0
		var hondo := (fondo + vuelo * 2) / 2.0
		var q := [cima_a, alero_a, alero_b, cima_b] if lado > 0 else [alero_a, cima_a, cima_b, alero_b]
		var uv := [Vector2(0, 0), Vector2(largo, 0), Vector2(largo, hondo), Vector2(0, hondo)] if lado > 0 else [Vector2(largo, 0), Vector2(0, 0), Vector2(0, hondo), Vector2(largo, hondo)]
		for i in [0, 2, 1, 0, 3, 2]:
			techo.set_uv(uv[i]); techo.add_vertex(q[i])
	techo.generate_normals()
	techo.commit(muros)
	muros.surface_set_material(0, mat_muro)
	muros.surface_set_material(1, mat_techo)
	var casa := MeshInstance3D.new()
	casa.mesh = muros
	casa.position = Vector3(c.x, 0, c.y)
	add_child(casa)
	# puerta y ventanas, como calcomanías pegadas al frente
	_calco(casa, "puerta", Vector3(0, 0, 0.03), true)
	_calco(casa, "ventana", Vector3(-2.3, 1.5, 0.03), false)
	_calco(casa, "ventana", Vector3(2.3, 1.5, 0.03), false)
	_choque(casa.position + Vector3(0, 2, -fondo / 2), Vector3(ancho, 4, fondo))

func _cara(st: SurfaceTool, q: Array, u: float) -> void:
	var n: Vector3 = (q[1] - q[0]).cross(q[3] - q[0]).normalized()
	var uv := [Vector2(0, 1), Vector2(u, 1), Vector2(u, 0), Vector2(0, 0)]
	for i in [0, 2, 1, 0, 3, 2]:
		st.set_normal(n); st.set_uv(uv[i]); st.add_vertex(q[i])

func _calco(padre: Node3D, nombre: String, pos: Vector3, al_suelo: bool) -> void:
	var s := Sprite3D.new()
	s.texture = load("res://arte/texturas/%s%s.png" % ["ps2_" if ps2 else "", nombre])
	s.pixel_size = 1.0 / (8.0 if ps2 else 16.0)
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR if ps2 else BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = true
	s.centered = not al_suelo
	if al_suelo:
		s.offset = Vector2(-s.texture.get_width() / 2.0, 0)
	s.position = pos
	padre.add_child(s)

## Un árbol: dibujo de Anokolisa (pixel) o tronco y copa de pocos polígonos (ps2).
func _arbol(pos: Vector3, v: int) -> void:
	if ps2:
		var tronco := MeshInstance3D.new()
		var cil := CylinderMesh.new()
		cil.top_radius = 0.22; cil.bottom_radius = 0.32; cil.height = 2.4; cil.radial_segments = 6; cil.rings = 1
		tronco.mesh = cil
		tronco.material_override = _color(Color("#6b4426"))
		tronco.position = pos + Vector3(0, 1.2, 0)
		add_child(tronco)
		for k in 2:
			var copa := MeshInstance3D.new()
			var esf := SphereMesh.new()
			esf.radius = 1.7 - k * 0.45; esf.height = 2.6 - k * 0.7; esf.radial_segments = 7; esf.rings = 3
			copa.mesh = esf
			copa.material_override = _color(COLOR_ARBOL[v].lightened(k * 0.12))
			copa.position = pos + Vector3(0.15 * k, 3.0 + k * 1.3, 0)
			add_child(copa)
	else:
		var s := Sprite3D.new()
		s.texture = load("res://arte/otros/arboles.png")
		s.region_enabled = true
		s.region_rect = Rect2(ARBOLES[v], Vector2(74, 124))
		_dibujo(s, pos, 124.0 / 2 - 4)
	_choque(pos + Vector3(0, 1, 0), Vector3(0.9, 2, 0.6))

func _roca(pos: Vector3, v: int) -> void:
	if ps2:
		var m := MeshInstance3D.new()
		var esf := SphereMesh.new()
		esf.radius = 0.7; esf.height = 1.6 if v != 1 else 0.9; esf.radial_segments = 5; esf.rings = 3
		m.mesh = esf
		m.material_override = _color(Color("#8a8494"))
		m.position = pos + Vector3(0, 0.45, 0)
		m.rotation.y = v
		add_child(m)
	else:
		var tipos := [Rect2(2, 19, 28, 43), Rect2(35, 19, 26, 27), Rect2(98, 19, 28, 43)]
		var s := Sprite3D.new()
		s.texture = load("res://arte/otros/rocas.png")
		s.region_enabled = true
		s.region_rect = tipos[v]
		_dibujo(s, pos, tipos[v].size.y / 2 - 1)
	_choque(pos + Vector3(0, 0.5, 0), Vector3(1.2, 1, 0.6))

## Pone un dibujo plano que siempre mira a la cámara (girando solo de lado).
func _dibujo(s: SpriteBase3D, pos: Vector3, alto_px: float) -> void:
	s.pixel_size = 1.0 / 16.0
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = true
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	s.position = pos + Vector3(0, alto_px / 16.0, 0)
	add_child(s)

func _hoguera(pos: Vector3) -> void:
	luz_fuego = OmniLight3D.new()
	luz_fuego.light_color = Color("#ff9a3c")
	luz_fuego.omni_range = 7.0
	luz_fuego.light_energy = 2.0
	luz_fuego.position = pos + Vector3(0, 1.2, 0)
	add_child(luz_fuego)
	if ps2:
		for i in 5:
			var lenio := MeshInstance3D.new()
			var caja := BoxMesh.new()
			caja.size = Vector3(1.2, 0.18, 0.18)
			lenio.mesh = caja
			lenio.material_override = _color(Color("#5a3a22"))
			lenio.position = pos + Vector3(0, 0.12, 0)
			lenio.rotation.y = i * PI / 5
			add_child(lenio)
		var llama := MeshInstance3D.new()
		var cono := CylinderMesh.new()
		cono.top_radius = 0.0; cono.bottom_radius = 0.3; cono.height = 0.8; cono.radial_segments = 5
		llama.mesh = cono
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#ffb347"); mat.emission_enabled = true; mat.emission = Color("#ff7a1a")
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		llama.material_override = mat
		llama.position = pos + Vector3(0, 0.5, 0)
		llama.name = "Llama"
		add_child(llama)
	else:
		var anillo := AnimatedSprite3D.new()
		anillo.sprite_frames = Comun.frames_simple("hoguera")
		_dibujo(anillo, pos, 14)
		anillo.play()
		var fuego := AnimatedSprite3D.new()
		fuego.sprite_frames = Comun.frames_simple("fuego")
		_dibujo(fuego, pos + Vector3(0, 0, 0.05), 20)
		fuego.shaded = false
		fuego.play()
	_choque(pos + Vector3(0, 0.5, 0), Vector3(1.4, 1, 1))

## Una persona: el dibujo animado (pixel) o un muñeco de bloques (ps2).
func _persona(tipo: String) -> Node3D:
	if not ps2:
		var s := AnimatedSprite3D.new()
		s.sprite_frames = Comun.frames_heroe() if tipo == "heroe" else Comun.frames_simple(tipo)
		s.pixel_size = 1.0 / 16.0
		s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		s.shaded = true
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var alto := 14.0 if tipo in ["heroe", "mago", "caballero"] else 30.0
		s.position.y = alto / 16.0
		s.name = "Dibujo"
		if tipo != "heroe":
			s.play()
		var caja := Node3D.new()
		caja.add_child(s)
		return caja
	# colores: piel, pelo, ropa de arriba, ropa de abajo
	var col: Array = {"heroe": ["#d9a373", "#3a2418", "#2f6fb5", "#3b3b4a"], "aldeana": ["#c98b5e", "#1f3a33", "#e8e2d0", "#4a3a2a"],
		"mago": ["#e0b48c", "#eeeeee", "#7b3fa0", "#5a2a78"], "caballero": ["#d6a27a", "#555555", "#9aa3ad", "#5c636b"]}[tipo]
	var raiz := Node3D.new()
	var partes := {
		"pierna_i": [Vector3(0.18, 0.75, 0.2), Vector3(-0.12, 0.0, 0), col[3]],
		"pierna_d": [Vector3(0.18, 0.75, 0.2), Vector3(0.12, 0.0, 0), col[3]],
		"cuerpo": [Vector3(0.52, 0.65, 0.3), Vector3(0, 0.75, 0), col[2]],
		"brazo_i": [Vector3(0.14, 0.6, 0.16), Vector3(-0.34, 0.8, 0), col[2]],
		"brazo_d": [Vector3(0.14, 0.6, 0.16), Vector3(0.34, 0.8, 0), col[2]],
		"cabeza": [Vector3(0.42, 0.42, 0.4), Vector3(0, 1.42, 0), col[0]],
		"pelo": [Vector3(0.46, 0.16, 0.44), Vector3(0, 1.8, -0.02), col[1]],
	}
	for n in partes:
		var p: Array = partes[n]
		var pivote := Node3D.new()      # las extremidades giran desde arriba (cadera u hombro)
		pivote.name = n
		pivote.position = p[1] + (Vector3(0, p[0].y, 0) if n.begins_with("pierna") or n.begins_with("brazo") else Vector3.ZERO)
		var m := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = p[0]
		m.mesh = caja
		m.material_override = _color(Color(p[2]))
		m.position = Vector3(0, -p[0].y / 2, 0) if n.begins_with("pierna") or n.begins_with("brazo") else Vector3(0, p[0].y / 2, 0)
		pivote.add_child(m)
		raiz.add_child(pivote)
	if tipo == "mago":
		var gorro := MeshInstance3D.new()
		var cono := CylinderMesh.new()
		cono.top_radius = 0; cono.bottom_radius = 0.42; cono.height = 0.8; cono.radial_segments = 6
		gorro.mesh = cono
		gorro.material_override = _color(Color("#5a2a78"))
		gorro.position = Vector3(0, 2.2, 0)
		raiz.add_child(gorro)
	return raiz

func _choque(centro: Vector3, tam: Vector3) -> void:
	var cuerpo := StaticBody3D.new()
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = tam
	forma.shape = caja
	cuerpo.position = centro
	cuerpo.add_child(forma)
	add_child(cuerpo)

func _mover_camara(suave: float) -> void:
	var desde := Vector3(0, 4.6, 7.0) if ps2 else Vector3(0, 10.5, 9.5)
	var meta := heroe.position + desde
	camara.position = camara.position.lerp(meta, suave)
	camara.look_at(heroe.position + Vector3(0, 1.0, 0))

func _physics_process(dt: float) -> void:
	t += dt
	var dir := Vector2.ZERO if hablando else Comun.entrada()
	heroe.velocity = Vector3(dir.x, 0, dir.y) * VELOCIDAD
	heroe.move_and_slide()
	heroe.position.y = 0.0   # el pueblo es plano: el héroe siempre pisa el suelo
	if ps2:
		_andar_munieco(figura, dir)
	else:
		mirando = Comun.animar(figura.get_node("Dibujo"), dir, mirando)
	_mover_camara(clamp(dt * 6.0, 0.0, 1.0))
	luz_fuego.light_energy = 1.8 + sin(t * 13.0) * 0.25 + sin(t * 7.3) * 0.2
	if ps2 and has_node("Llama"):
		get_node("Llama").scale.y = 1.0 + sin(t * 15.0) * 0.15

## Anima el muñeco de bloques: gira hacia donde camina y mueve brazos y piernas.
func _andar_munieco(m: Node3D, dir: Vector2) -> void:
	var paso := 0.0
	if dir.length() > 0.1:
		m.rotation.y = lerp_angle(m.rotation.y, atan2(dir.x, dir.y), 0.25)
		paso = sin(t * 11.0) * 0.7
	for n in ["pierna_i", "brazo_d"]:
		m.get_node(n).rotation.x = lerp(m.get_node(n).rotation.x, paso, 0.3)
	for n in ["pierna_d", "brazo_i"]:
		m.get_node(n).rotation.x = lerp(m.get_node(n).rotation.x, -paso, 0.3)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("menu"):
		get_tree().change_scene_to_file("res://escenas/menu.tscn")
	elif e.is_action_pressed("hablar"):
		if hablando:
			hablando = false
			Comun.decir(texto, "")
			return
		for g in gente:
			if g[0].position.distance_to(heroe.position) < 1.8:
				hablando = true
				Comun.decir(texto, g[1])
