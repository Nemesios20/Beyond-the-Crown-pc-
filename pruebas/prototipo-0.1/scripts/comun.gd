## Cosas compartidas del laboratorio: leer el mapa y animar los dibujos.
class_name Comun

## Lee datos/pueblo.json: dónde va cada casa, árbol, roca, vecino y la tienda.
static func datos() -> Dictionary:
	var f := FileAccess.open("res://datos/pueblo.json", FileAccess.READ)
	return JSON.parse_string(f.get_as_text())

## Lee datos/inicio.json: los diálogos de la parte 1 ("El inicio").
static func inicio() -> Dictionary:
	var f := FileAccess.open("res://datos/inicio.json", FileAccess.READ)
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
## "carpeta" es "heroe" (ropa de salir) o "heroe_dormir" (ropa de dormir).
static func frames_heroe(carpeta: String = "heroe") -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for dir in ["abajo", "lado", "arriba"]:
		_agregar(sf, "idle_" + dir, "res://arte/%s/idle_%s.png" % [carpeta, dir], 64, 6)
		_agregar(sf, "andar_" + dir, "res://arte/%s/andar_%s.png" % [carpeta, dir], 64, 10)
	return sf

## Animaciones del héroe para la vista cenital: el mismo personaje dibujado visto desde arriba.
## "carpeta" es "heroe" (ropa de salir) o "heroe_dormir" (ropa de dormir).
static func frames_heroe_cenital(carpeta: String = "heroe") -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for dir in ["abajo", "lado", "arriba"]:
		_agregar(sf, "idle_" + dir, "res://arte/%s_cenital/idle_%s.png" % [carpeta, dir], 48, 5)
		_agregar(sf, "andar_" + dir, "res://arte/%s_cenital/andar_%s.png" % [carpeta, dir], 48, 8)
	return sf

## Animación de un vecino o de la hoguera.
static func frames_simple(nombre: String) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	var lado := 64 if nombre in ["aldeana", "aldeano", "tendero"] else 32
	_agregar(sf, "default", "res://arte/otros/%s.png" % nombre, lado, 10 if nombre == "fuego" else 6)
	return sf

## Animación cenital de un vecino o del tendero: dibujo visto desde arriba, quieto (respira y parpadea).
static func frames_simple_cenital(nombre: String) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	_agregar(sf, "default", "res://arte/otros/cenital_%s.png" % nombre, 48, 4)
	return sf

## Elige la animación según hacia dónde camina.
static func animar(sprite: AnimatedSprite3D, dir: Vector2, mirando: String) -> String:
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
