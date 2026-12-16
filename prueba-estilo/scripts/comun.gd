## Cosas que comparten las tres versiones: el mapa del pueblo, las animaciones,
## los controles y la caja de diálogo.
class_name Comun

static var estilo_3d := "pixel"   # "pixel" o "ps2"
static var auto := false          # para las capturas: el héroe camina solo
static var _t_auto := 0.0

## Lee datos/pueblo.json: dónde va cada casa, árbol, roca y vecino.
static func datos() -> Dictionary:
	var f := FileAccess.open("res://datos/pueblo.json", FileAccess.READ)
	return JSON.parse_string(f.get_as_text())

## Corta una hoja de animación en cuadros iguales y los mete en una animación.
static func _agregar(sf: SpriteFrames, nombre: String, ruta: String, lado: int, fps: float) -> void:
	var hoja: Texture2D = load(ruta)
	var alto := hoja.get_height()
	sf.add_animation(nombre)
	sf.set_animation_speed(nombre, fps)
	for i in hoja.get_width() / lado:
		var cuadro := AtlasTexture.new()
		cuadro.atlas = hoja
		cuadro.region = Rect2(i * lado, 0, lado, alto)
		sf.add_frame(nombre, cuadro)

## Animaciones del héroe: quieto y andando, hacia abajo, de lado y hacia arriba.
static func frames_heroe() -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for dir in ["abajo", "lado", "arriba"]:
		_agregar(sf, "idle_" + dir, "res://arte/heroe/idle_%s.png" % dir, 64, 6)
		_agregar(sf, "andar_" + dir, "res://arte/heroe/andar_%s.png" % dir, 64, 10)
	return sf

## Animación de un vecino o de la hoguera.
static func frames_simple(nombre: String) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	var lado := 64 if nombre == "aldeana" else 32
	_agregar(sf, "default", "res://arte/otros/%s.png" % nombre, lado, 10 if nombre == "fuego" else 6)
	return sf

## Dirección que pide el jugador (teclado o mando), de -1 a 1.
static func entrada() -> Vector2:
	if auto:
		_t_auto += 1.0 / 60.0
		if _t_auto < 1.6: return Vector2(0, -1)
		if _t_auto < 2.6: return Vector2(1, 0)
		if _t_auto < 3.4: return Vector2(0, -1)
		return Vector2.ZERO
	return Input.get_vector("izquierda", "derecha", "arriba", "abajo")

## Elige la animación según hacia dónde camina.
static func animar(sprite, dir: Vector2, mirando: String) -> String:
	if dir.length() > 0.1:
		if abs(dir.x) > abs(dir.y):
			mirando = "lado"
			sprite.flip_h = dir.x < 0
		else:
			mirando = "abajo" if dir.y > 0 else "arriba"
		sprite.play("andar_" + mirando)
	else:
		sprite.play("idle_" + mirando)
	return mirando

## Caja de diálogo abajo de la pantalla y la ayuda de controles arriba.
static func interfaz(padre: Node, titulo: String) -> Label:
	var capa := CanvasLayer.new()
	padre.add_child(capa)
	var ayuda := Label.new()
	ayuda.text = titulo + "   ·   WASD mover · E hablar · Esc menú"
	ayuda.add_theme_font_size_override("font_size", 8)
	ayuda.add_theme_color_override("font_outline_color", Color.BLACK)
	ayuda.add_theme_constant_override("outline_size", 3)
	ayuda.position = Vector2(4, 2)
	capa.add_child(ayuda)
	var caja := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.08, 0.07, 0.12, 0.92)
	estilo.border_color = Color(0.95, 0.8, 0.45)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(3)
	estilo.content_margin_left = 6; estilo.content_margin_right = 6
	estilo.content_margin_top = 4; estilo.content_margin_bottom = 4
	caja.add_theme_stylebox_override("panel", estilo)
	caja.position = Vector2(12, 164)
	caja.size = Vector2(360, 44)
	caja.visible = false
	capa.add_child(caja)
	var texto := Label.new()
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.custom_minimum_size = Vector2(348, 0)
	texto.add_theme_font_size_override("font_size", 9)
	caja.add_child(texto)
	return texto

## Muestra u oculta el diálogo.
static func decir(texto: Label, frase: String) -> void:
	texto.text = frase
	texto.get_parent().visible = frase != ""
