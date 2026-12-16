## Versión 2D, vista desde arriba como Minish Cap, con el arte de Anokolisa.
extends Node2D

const T := 16.0            # una casilla mide 16 píxeles
const VELOCIDAD := 75.0
const ARBOLES := [Vector2(3, 2), Vector2(83, 2), Vector2(3, 130), Vector2(83, 130)]   # esquina de cada árbol con hojas en su hoja

var heroe: CharacterBody2D
var sprite: AnimatedSprite2D
var mirando := "abajo"
var gente: Array = []      # [nodo, frase]
var texto: Label
var hablando := false

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#3b7a2e"))
	var d := Comun.datos()
	var suelo := Sprite2D.new()
	suelo.texture = load("res://arte/suelo.png")
	suelo.centered = false
	suelo.z_index = -10
	add_child(suelo)
	# todo lo que tiene altura va en un nodo con orden por Y: lo de abajo tapa a lo de arriba
	var mundo := Node2D.new()
	mundo.y_sort_enabled = true
	add_child(mundo)
	for c in d.casas:
		var s := _sprite(load("res://arte/casas/%s.png" % c.modelo), Rect2(0, 0, 128, 137), Vector2(c.x, c.y) * T, mundo)
		_choque(s.position + Vector2(0, -22), Vector2(124, 44))
	var hoja_arboles: Texture2D = load("res://arte/otros/arboles.png")
	for a in d.arboles:
		var s := _sprite(hoja_arboles, Rect2(ARBOLES[int(a.v)], Vector2(74, 124)), Vector2(a.x, a.y) * T, mundo)
		_choque(s.position + Vector2(0, -6), Vector2(14, 10))
	var rocas: Texture2D = load("res://arte/otros/rocas.png")
	var tipos_roca := [Rect2(2, 19, 28, 43), Rect2(35, 19, 26, 27), Rect2(98, 19, 28, 43)]
	for r in d.rocas:
		var s := _sprite(rocas, tipos_roca[int(r.v)], Vector2(r.x, r.y) * T, mundo)
		_choque(s.position + Vector2(0, -5), Vector2(20, 10))
	var hoguera := AnimatedSprite2D.new()
	hoguera.sprite_frames = Comun.frames_simple("hoguera")
	hoguera.offset = Vector2(0, -12)
	hoguera.position = Vector2(d.hoguera.x, d.hoguera.y) * T
	hoguera.play()
	mundo.add_child(hoguera)
	var fuego := AnimatedSprite2D.new()
	fuego.sprite_frames = Comun.frames_simple("fuego")
	fuego.offset = Vector2(0, -20)
	fuego.position = Vector2(0, 0.5)
	fuego.play()
	hoguera.add_child(fuego)
	_choque(hoguera.position + Vector2(0, -4), Vector2(22, 10))
	for g in d.gente:
		var v := AnimatedSprite2D.new()
		v.sprite_frames = Comun.frames_simple(g.tipo)
		v.offset = Vector2(0, -30) if g.tipo == "aldeana" else Vector2(0, -14)
		v.position = Vector2(g.x, g.y) * T
		v.play()
		mundo.add_child(v)
		_choque(v.position + Vector2(0, -3), Vector2(12, 8))
		gente.append([v, g.texto])
	# el héroe
	heroe = CharacterBody2D.new()
	heroe.position = Vector2(d.inicio.x, d.inicio.y) * T
	var forma := CollisionShape2D.new()
	var caja := RectangleShape2D.new()
	caja.size = Vector2(10, 6)
	forma.shape = caja
	forma.position = Vector2(0, -3)
	heroe.add_child(forma)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = Comun.frames_heroe()
	sprite.offset = Vector2(0, -18)
	heroe.add_child(sprite)
	mundo.add_child(heroe)
	var cam := Camera2D.new()
	cam.limit_left = 0; cam.limit_top = 0
	cam.limit_right = int(d.ancho * T); cam.limit_bottom = int(d.alto * T)
	cam.position_smoothing_enabled = true
	heroe.add_child(cam)
	# bordes del mapa
	_choque(Vector2(d.ancho * T / 2, -4), Vector2(d.ancho * T, 8))
	_choque(Vector2(d.ancho * T / 2, d.alto * T + 4), Vector2(d.ancho * T, 8))
	_choque(Vector2(-4, d.alto * T / 2), Vector2(8, d.alto * T))
	_choque(Vector2(d.ancho * T + 4, d.alto * T / 2), Vector2(8, d.alto * T))
	texto = Comun.interfaz(self, "Estilo 2D")

## Pone una imagen con su "pie" (abajo al centro) en el punto dado.
func _sprite(tex: Texture2D, region: Rect2, pie: Vector2, padre: Node) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.region_enabled = true
	s.region_rect = region
	s.offset = Vector2(0, -region.size.y / 2)
	s.position = pie
	padre.add_child(s)
	return s

## Un rectángulo invisible que no deja pasar al héroe.
func _choque(centro: Vector2, tam: Vector2) -> void:
	var cuerpo := StaticBody2D.new()
	var forma := CollisionShape2D.new()
	var caja := RectangleShape2D.new()
	caja.size = tam
	forma.shape = caja
	cuerpo.position = centro
	cuerpo.add_child(forma)
	add_child(cuerpo)

func _physics_process(_dt: float) -> void:
	var dir := Vector2.ZERO if hablando else Comun.entrada()
	heroe.velocity = dir * VELOCIDAD
	heroe.move_and_slide()
	mirando = Comun.animar(sprite, dir, mirando)

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("menu"):
		get_tree().change_scene_to_file("res://escenas/menu.tscn")
	elif e.is_action_pressed("hablar"):
		if hablando:
			hablando = false
			Comun.decir(texto, "")
			return
		for g in gente:
			if g[0].position.distance_to(heroe.position) < 28:
				hablando = true
				Comun.decir(texto, g[1])
