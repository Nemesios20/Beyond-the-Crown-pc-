extends Node3D
## Laboratorio 0.1 (PRUEBA APARTE, no es el juego).
## Prueba: pueblo 3D con estructuras más limpias, cámara movible (modo libre y modo que sigue),
## movimiento relativo a la cámara con aceleración y frenado, esquive, hablar con NPC,
## tienda con luntos y menú estilo PC con controles que se pueden cambiar.
## Parte 1 de "El inicio": casa de Elián (cuarto arriba, cocina abajo y armario), misiones
## con aviso arriba a la izquierda, elección A/B en el diálogo y cambiarse de ropa con un fundido.
## Parte 2: tienda de Vellambre (fachada e interior), don Isidro, compra del franger,
## dinero con la moneda en el HUD y el encapuchado al salir de la tienda.

enum ModoCama { LIBRE, SEGUIR }

const VELOCIDAD := 5.0
const ACELERACION := 26.0
const FRENADO := 30.0
const DIST_MIN := 4.0
const DIST_MAX := 14.0
const PITCH := 0.62
const FOV_EXTERIOR := 45.0
# Cámara cenital de interiores (casa y tienda): mira desde arriba en ángulo empinado,
# como un cuarto de muñecas, para que se vea todo el cuarto sin techo.
# 1.30 rad (≈74,5°) deja ver el suelo casi hasta la pared sur (que ya es alta como las demás).
const PITCH_CENITAL := 1.30
const FOV_CENITAL := 34.0
const COLOR_AFUERA := Color("#2f6b26")          # verde del suelo exterior
const COLOR_AFUERA_CENITAL := Color("#000000")  # negro alrededor de los interiores (como en los juegos de cuartos)
const CAMARA_CASA_CENITAL := 29.0                     # distancia fija de la cámara en la casa
const CAMARA_TIENDA_CENITAL := 19.0                   # distancia fija de la cámara en la tienda
const CENTRO_CENITAL_CASA := Vector3(0.0, 0.6, 0.7)   # a dónde mira la cámara en la casa
const CENTRO_CENITAL_TIENDA := Vector3(0.0, 0.6, 0.8) # a dónde mira la cámara en la tienda
const VEL_CENITAL := 8.0
# En la vista cenital cada persona usa un dibujo visto desde arriba, tumbado en el suelo
# (4 cm por encima, para no chocar con el suelo ni con las alfombras).
const CENITAL_Y := 0.04
const VEL_ESQUIVE := 13.0
const DURACION_ESQUIVE := 0.28
const ESPERA_ESQUIVE := 0.62
const VEL_GIRO_CAMARA := 2.2
const VEL_SEGUIR_CAMARA := 3.5
const PAUSA_MANUAL_CAMARA := 0.9
const ARBOLES := [Vector2(3, 2), Vector2(83, 2), Vector2(3, 130), Vector2(83, 130)]
const MUROS := {"casa_madera": ["blanco", "madera"], "casa_verde": ["blanco", "verde"], "casa_ladrillo": ["ladrillo", "madera"], "casa_troncos": ["troncos", "verde"]}
const ACCIONES_CONTROLES := [
	["arriba", "Mover arriba"],
	["abajo", "Mover abajo"],
	["izquierda", "Mover izquierda"],
	["derecha", "Mover derecha"],
	["hablar", "Hablar / continuar"],
	["esquivar", "Esquivar"],
	["camara_izq", "Girar cámara a la izquierda"],
	["camara_der", "Girar cámara a la derecha"],
	["cambiar_camara", "Cambiar cámara (libre / sigue)"],
]
const NOMBRES_BOTONES := {0: "A", 1: "B", 2: "X", 3: "Y", 4: "Back", 5: "Guide", 6: "Start", 7: "L3", 8: "R3", 9: "LB", 10: "RB", 11: "D-Pad ↑", 12: "D-Pad ↓", 13: "D-Pad ←", 14: "D-Pad →"}

# --- Casa de Elián (parte 1 de "El inicio"): todo se mide desde el centro de la casa ---
const CASA := Vector3(200, 0, 10)            # centro de la casa en el mundo
const CASA_X0 := -8.0                        # límites de la casa en coordenadas locales
const CASA_X1 := 8.0
const CASA_Z0 := -7.0
const CASA_Z1 := 7.0
const LOFT_ALTURA := 1.2                     # el cuarto está arriba; la cocina, abajo
const LOFT_Z := 0.5                          # el cuarto ocupa z <= 0.5; la cocina, z >= 0.5
const ESCALERA_X0 := 4.8                     # escalera que baja del cuarto a la cocina
const ESCALERA_X1 := 8.0                     # llega hasta la pared del este
const ESCALERA_Z0 := 0.5
const ESCALERA_Z1 := 4.0
const ESCALERA_ESCALONES := 5
const PUERTA_LOCAL := Vector2(-2.0, 6.45)    # felpudo de la puerta (sale a Robledal)
const ARMARIO_LOCAL := Vector2(-0.6, -5.55)  # delante del armario
const CAMA_LOCAL := Vector2(-5.0, -5.3)      # donde se levanta Elián
const MADRE_LOCAL := Vector2(-5.5, 3.5)      # Lucía, junto a la lumbre
const PADRE_LOCAL := Vector2(-1.0, 3.05)     # Ramiro, sentado a la mesa

# --- Casa de Elian vista por fuera, en Robledal (parte 2) ---
const CASA_PUEBLO := Vector3(16, 0, 22)       # fachada de su casa en el pueblo (mira al sur)
const CASA_PUEBLO_ANCHO := 8.0
const CASA_PUEBLO_FONDO := 6.0
const CAPA_CAMARA := 2                        # capa de los solidos que frenan la camara (edificios vistos desde fuera)

# --- Tienda de Vellambre (parte 2 de "El inicio") ---
const TIENDA_POS := Vector3(24, 0, 13.2)          # fachada de la tienda (mira al sur, a la plaza)
const TIENDA_ANCHO := 8.0
const TIENDA_FONDO := 6.0
const TIENDA_PUERTA_LOCAL := Vector2(0.0, 0.65)   # felpudo de la tienda (por fuera, local a TIENDA_POS)
const TIENDA_INT := Vector3(240, 0, 10)           # interior de la tienda (local aparte, como la casa)
const TIENDA_SALIDA_LOCAL := Vector2(0.0, 3.45)   # felpudo de salida (por dentro)
const TIENDA_ATENDER_LOCAL := Vector2(0.0, -0.75) # delante del mostrador
const TIENDA_ISIDRO_LOCAL := Vector2(0.0, -2.45)  # don Isidro, detrás del mostrador
const ENCAPUCHADO_POS := Vector3(21.1, 0, 15.7)   # donde aparece el encapuchado
const NOTA_FIN_PARTE_2 := "La vuelta a casa, la escuela y los tutoriales llegan en la parte 3."

var datos: Dictionary
var heroe: CharacterBody3D
var figura: Node3D
var dibujo_heroe: AnimatedSprite3D
var dibujo_y_base := 0.875
var dibujo_cenital: AnimatedSprite3D      # a Elián visto desde arriba (solo se ve en cenital)
var dibujo_cenital_y_base := CENITAL_Y
var mirando_cenital := "abajo"
var dibujos_cenitales: Array = []         # pares [dibujo de pie, dibujo visto desde arriba] de cada persona
var mirando := "abajo"
var mirando_mundo := Vector3(0, 0, 1)
var camara: Camera3D
var modo_camara := ModoCama.LIBRE
var camara_yaw_meta := 0.0
var camara_yaw := 0.0
var camara_dist_meta := 9.5
var camara_dist := 9.5
var camara_centro := Vector3.ZERO
var camara_cenital := 0.0      # 0 = camara normal (exterior), 1 = cenital (interior)
var tiempo_manual_camara := 0.0
var direccion_actual := Vector3.ZERO
var direccion_fijada := Vector3.ZERO
var input_fijado := Vector2.ZERO
var esquivando := false
var esquive_t := 0.0
var esquive_dir := Vector3(0, 0, 1)
var esquive_espera := 0.0
var gente: Array = []          # [nodo, nombre, [textos], es_mercader]
var hablando := false
var dialogo_npc := -1
var dialogo_paso := 0
var tienda_abierta := false
var luntos := 0
var mochila := {}
var t := 0.0
var luz_fuego: OmniLight3D
var luz_lumbre: OmniLight3D
var nodo_encapuchado: Node3D
var humo_chimenea: Array = []
var techos_casa: Array = []    # techo y vigas de la casa (se ocultan en la vista cenital)
var techos_tienda: Array = []  # techo y vigas de la tienda (se ocultan en la vista cenital)
var suelo_afuera: MeshInstance3D   # gran plano verde que rodea el mapa
var mat_afuera: StandardMaterial3D # su material verde (exterior)
var mat_afuera_negro: StandardMaterial3D # material negro sin luz para la vista cenital

# Parte 1 de "El inicio"
var etapa := "menu"            # menu, despertar, bajar, cambiar, salir, fuera
var guion_activo := false
var guion_cola: Array = []
var guion_indice := 0
var guion_final := ""
var opciones_abiertas := false
var opciones_actuales: Array = []
var ramas_actuales: Array = []
var opcion_actual := 0
var cocina_vista := false
var cambiando_ropa := false
var transicion := false
var pajama := false            # true mientras Elián lleva la ropa de dormir
var noticia_tiempo := 0.0
var mision_tiempo := 0.0
var guion_clave := ""          # de qué guion viene la cola actual ("encapuchado", "dinero"...)

# Parte 2 de "El inicio"
var dinero_dado := false       # true cuando mamá ya le dio los 20 luntos en la puerta
var en_tienda := false         # true mientras Elián está dentro de la tienda de Vellambre
var guion_tienda_visto := false
var franger_comprado := false
var despedida_vista := false
var encapuchado_visto := false

# Interfaz
var etiqueta_ayuda: Label
var caja_dialogo: PanelContainer
var nombre_dialogo: Label
var texto_dialogo: Label
var pista_dialogo: Label
var aviso: Label
var etiqueta_luntos: Label
var icono_luntos: TextureRect
var etiqueta_mochila: Label
var etiqueta_camara: Label
var panel_tienda: PanelContainer
var titulo_tienda: Label
var etiqueta_tienda_luntos: Label
var icono_tienda_luntos: TextureRect
var mensaje_tienda: Label
var mision_panel: PanelContainer
var mision_titulo: Label
var mision_texto: Label
var mision_nota: Label
var caja_opciones: PanelContainer
var opciones_caja: VBoxContainer
var etiquetas_opciones: Array = []
var noticia: Label
var fundido: ColorRect
var tween_fundido: Tween

# Menús y controles
var menu_principal: ColorRect
var menu_pausa: ColorRect
var menu_controles: ColorRect
var b_jugar: Button
var b_controles_menu: Button
var b_salir: Button
var b_reanudar: Button
var b_controles_pausa: Button
var b_menu_inicio: Button
var b_salir_pausa: Button
var b_restablecer: Button
var b_volver_controles: Button
var botones_controles := {}
var pista_controles: Label
var en_menu_principal := false
var pausa_abierta := false
var controles_abierto := false
var controles_origen := "principal"
var esperando_accion := ""
var eventos_defecto := {}
var ruta_controles := "user://controles.cfg"

# Pruebas automáticas
var prueba_auto := false
var _ok := 0
var _fallos := 0

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	prueba_auto = args.has("--prueba")
	datos = Comun.datos()
	luntos = int(datos.get("luntos_iniciales", 30))
	for item in datos.tienda:
		mochila[item.id] = 0
	_ambiente()
	_suelo()
	_casa_interior()
	_casa_elian_pueblo()
	_tienda_edificio()
	_tienda_interior()
	for c in datos.casas:
		_casa(c)
	for a in datos.arboles:
		_arbol(Vector3(a.x, 0, a.y), int(a.v))
	for r in datos.rocas:
		_roca(Vector3(r.x, 0, r.y), int(r.v))
	_hoguera(Vector3(datos.hoguera.x, 0, datos.hoguera.y))
	for g in datos.gente:
		var n := _persona(g.tipo)
		n.position = Vector3(g.x, 0, g.y)
		add_child(n)
		_choque(n.position + Vector3(0, 0.8, 0), Vector3(0.8, 1.6, 0.6))
		gente.append([n, g.nombre, g.get("textos", []), bool(g.get("mercader", false))])
	_bordes()
	nodo_encapuchado = _persona("encapuchado")
	nodo_encapuchado.position = ENCAPUCHADO_POS
	nodo_encapuchado.visible = false
	add_child(nodo_encapuchado)
	_heroe()
	_camara()
	_interfaz()
	_guardar_defectos()
	if not prueba_auto:
		_cargar_controles()
	_actualizar_botones_controles()
	_actualizar_etiqueta_camara()
	_actualizar_hud()
	_mostrar_menu_principal()
	if prueba_auto:
		_prueba.call_deferred()
	else:
		for arg in args:
			if arg.begins_with("--escena=") or arg.begins_with("--captura="):
				_preparar_captura.call_deferred(args)
				break

func _en_partida() -> bool:
	return not en_menu_principal and not pausa_abierta and not controles_abierto

func _process(delta: float) -> void:
	tiempo_manual_camara = maxf(0.0, tiempo_manual_camara - delta)
	if _en_partida() and not tienda_abierta and not guion_activo and not transicion:
		# En interiores la cámara es fija (cenital): no se gira, no se hace zoom ni sigue al héroe.
		if not _en_cenital():
			# Girar la cámara con Q / E o el stick derecho.
			var giro := Input.get_axis("camara_izq", "camara_der")
			if absf(giro) > 0.05:
				camara_yaw_meta += giro * VEL_GIRO_CAMARA * delta
				tiempo_manual_camara = PAUSA_MANUAL_CAMARA
			# Zoom con los gatillos del mando (la rueda del ratón va en _unhandled_input).
			var zoom := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
			if absf(zoom) > 0.08:
				camara_dist_meta = clampf(camara_dist_meta - zoom * 7.0 * delta, DIST_MIN, DIST_MAX)
			# En modo SEGUIR la cámara se coloca sola detrás de hacia dónde corre el héroe.
			if modo_camara == ModoCama.SEGUIR and direccion_actual.length() > 0.1 and tiempo_manual_camara <= 0.0:
				var yaw_objetivo := atan2(-direccion_actual.x, -direccion_actual.z)
				camara_yaw_meta = lerp_angle(camara_yaw_meta, yaw_objetivo, 1.0 - exp(-VEL_SEGUIR_CAMARA * delta))
	_actualizar_camara(delta)
	_actualizar_aviso()
	_actualizar_mision(delta)
	if noticia_tiempo > 0.0:
		noticia_tiempo = maxf(0.0, noticia_tiempo - delta)
		if noticia_tiempo <= 0.0:
			noticia.visible = false
	if not humo_chimenea.is_empty():
		_animar_humo()

func _physics_process(delta: float) -> void:
	t += delta
	esquive_espera = maxf(0.0, esquive_espera - delta)
	var deseada := Vector3.ZERO
	if _en_partida() and not hablando and not tienda_abierta and not transicion:
		deseada = _direccion_deseada()
		if Input.is_action_just_pressed("esquivar"):
			_intentar_esquivar()
	direccion_actual = deseada
	if deseada.length() > 0.1 and not esquivando:
		mirando_mundo = deseada.normalized()
	if esquivando:
		esquive_t += delta
		var p := clampf(esquive_t / DURACION_ESQUIVE, 0.0, 1.0)
		var vel := lerpf(VEL_ESQUIVE, VELOCIDAD, p * p)
		heroe.velocity = Vector3(esquive_dir.x * vel, 0.0, esquive_dir.z * vel)
		if esquive_t >= DURACION_ESQUIVE:
			esquivando = false
			heroe.velocity = esquive_dir * VELOCIDAD
	else:
		var meta := deseada * VELOCIDAD
		var tasa := ACELERACION if deseada.length() > 0.05 else FRENADO
		heroe.velocity = heroe.velocity.move_toward(meta, tasa * delta)
	heroe.move_and_slide()
	heroe.position.y = _altura_suelo(heroe.position)
	_animar_heroe(deseada)
	luz_fuego.light_energy = 1.8 + sin(t * 13.0) * 0.25 + sin(t * 7.3) * 0.2
	if luz_lumbre != null:
		luz_lumbre.light_energy = 1.6 + sin(t * 9.0) * 0.2 + sin(t * 5.1) * 0.15
	if _en_partida() and not guion_activo and not transicion and etapa == "bajar":
		_comprobar_cocina()

func _animar_heroe(deseada: Vector3) -> void:
	if dibujo_heroe == null:
		return
	var dir_mundo := esquive_dir if esquivando else deseada
	var pantalla := Vector2.ZERO
	if dir_mundo.length() > 0.1:
		pantalla = _a_pantalla(dir_mundo, camara_yaw)
	mirando = Comun.animar(dibujo_heroe, pantalla, mirando)
	var salto := 0.0
	var velocidad := 1.0
	if esquivando:
		var p := clampf(esquive_t / DURACION_ESQUIVE, 0.0, 1.0)
		salto = sin(p * PI) * 0.22
		velocidad = 1.8
	elif deseada.length() > 0.05:
		velocidad = clampf(heroe.velocity.length() / VELOCIDAD, 0.35, 1.0)
	dibujo_heroe.position.y = dibujo_y_base + salto
	dibujo_heroe.speed_scale = velocidad
	# El dibujo visto desde arriba (vista cenital) se anima igual, con sus propias hojas.
	if dibujo_cenital != null:
		mirando_cenital = Comun.animar(dibujo_cenital, pantalla, mirando_cenital)
		dibujo_cenital.position.y = dibujo_cenital_y_base + salto
		dibujo_cenital.speed_scale = velocidad

## Cambia la ropa de Elián: el dibujo de pie y el de la vista cenital.
func _ropa_heroe(carpeta: String) -> void:
	dibujo_heroe.sprite_frames = Comun.frames_heroe(carpeta)
	if dibujo_cenital != null:
		dibujo_cenital.sprite_frames = Comun.frames_heroe_cenital(carpeta)

## Convierte lo que marcas en el teclado (x = derecha, y = abajo en pantalla) en dirección del mundo,
## teniendo en cuenta hacia dónde mira la cámara. Si la cámara gira, W sigue yendo hacia adelante en pantalla.
func _a_mundo(inp: Vector2, yaw: float) -> Vector3:
	var c := cos(yaw)
	var s := sin(yaw)
	return Vector3(inp.x * c + inp.y * s, 0.0, -inp.x * s + inp.y * c)

## Lo contrario: de una dirección del mundo a lo que se ve en pantalla (para el dibujo del héroe).
func _a_pantalla(dir_mundo: Vector3, yaw: float) -> Vector2:
	var c := cos(yaw)
	var s := sin(yaw)
	return Vector2(dir_mundo.x * c - dir_mundo.z * s, dir_mundo.x * s + dir_mundo.z * c)

func _direccion_deseada() -> Vector3:
	var inp := Input.get_vector("izquierda", "derecha", "arriba", "abajo")
	if inp.length() < 0.12:
		input_fijado = Vector2.ZERO
		direccion_fijada = Vector3.ZERO
		return Vector3.ZERO
	if modo_camara == ModoCama.LIBRE:
		# La cámara manda siempre: W va hacia donde mira la cámara.
		return _a_mundo(inp, camara_yaw)
	# Modo SEGUIR: la dirección se fija al pulsar, así el héroe no hace círculos
	# mientras la cámara gira sola detrás de él.
	if input_fijado.distance_to(inp) > 0.25 or direccion_fijada == Vector3.ZERO:
		input_fijado = inp
		direccion_fijada = _a_mundo(inp, camara_yaw).normalized()
	return direccion_fijada * minf(inp.length(), 1.0)

func _intentar_esquivar() -> bool:
	if not _en_partida() or tienda_abierta or esquivando or esquive_espera > 0.0:
		return false
	var d := direccion_actual
	if d.length() < 0.1:
		d = mirando_mundo
	if d.length() < 0.1:
		d = Vector3(0, 0, 1)
	esquive_dir = d.normalized()
	esquivando = true
	esquive_t = 0.0
	esquive_espera = ESPERA_ESQUIVE
	return true

func _alternar_modo_camara() -> void:
	if not _en_partida() or tienda_abierta or _en_cenital():
		return
	modo_camara = ModoCama.SEGUIR if modo_camara == ModoCama.LIBRE else ModoCama.LIBRE
	input_fijado = Vector2.ZERO
	direccion_fijada = Vector3.ZERO
	tiempo_manual_camara = 0.0
	_actualizar_etiqueta_camara()

func _actualizar_etiqueta_camara() -> void:
	if etiqueta_camara == null:
		return
	if _en_cenital():
		etiqueta_camara.text = "Cámara: cenital (interior)"
	elif modo_camara == ModoCama.SEGUIR:
		etiqueta_camara.text = "Cámara: sigue al héroe (C cambia)"
	else:
		etiqueta_camara.text = "Cámara: libre (C cambia)"

func _input(e: InputEvent) -> void:
	# Mientras se cambia un control, la siguiente tecla o botón del mando es la nueva asignación.
	if esperando_accion != "":
		if e is InputEventKey and e.pressed and not e.echo:
			get_viewport().set_input_as_handled()
			if e.keycode == KEY_ESCAPE or e.physical_keycode == KEY_ESCAPE:
				_cancelar_rebind()
			else:
				_asignar_tecla(esperando_accion, e)
		elif e is InputEventJoypadButton and e.pressed:
			get_viewport().set_input_as_handled()
			_asignar_boton(esperando_accion, e.button_index)
		elif e is InputEventJoypadMotion and absf(e.axis_value) > 0.6:
			get_viewport().set_input_as_handled()
			_asignar_eje(esperando_accion, e.axis, 1.0 if e.axis_value > 0.0 else -1.0)
		return
	# Opciones del guion (parte 1): ↑/↓ o W/S para moverse, 1/2 para elegir directo.
	if guion_activo and opciones_abiertas and e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_UP, KEY_W:
				get_viewport().set_input_as_handled()
				_mover_opcion(-1)
				return
			KEY_DOWN, KEY_S:
				get_viewport().set_input_as_handled()
				_mover_opcion(1)
				return
			KEY_1, KEY_KP_1:
				get_viewport().set_input_as_handled()
				_elegir_opcion(0)
				return
			KEY_2, KEY_KP_2:
				get_viewport().set_input_as_handled()
				_elegir_opcion(1)
				return
	# Esc: vuelve atrás o abre la pausa.
	if e is InputEventKey and e.pressed and not e.echo and (e.keycode == KEY_ESCAPE or e.physical_keycode == KEY_ESCAPE):
		get_viewport().set_input_as_handled()
		_pulsar_escape()

func _pulsar_escape() -> void:
	if guion_activo:
		return  # durante el guion no se abre la pausa ni se cancela con Esc
	if controles_abierto:
		_cerrar_controles()
	elif tienda_abierta:
		_cerrar_tienda()
	elif hablando:
		_cerrar_dialogo()
	elif pausa_abierta:
		_cerrar_pausa()
	elif not en_menu_principal:
		_abrir_pausa()

func _unhandled_input(e: InputEvent) -> void:
	if guion_activo and opciones_abiertas:
		if e.is_action_pressed("arriba"):
			_mover_opcion(-1)
			return
		if e.is_action_pressed("abajo"):
			_mover_opcion(1)
			return
	if e.is_action_pressed("hablar"):
		_pulsar_hablar()
	elif e.is_action_pressed("cambiar_camara"):
		_alternar_modo_camara()
	elif e is InputEventMouseMotion and _en_partida() and not tienda_abierta and not _en_cenital() and (e.button_mask & MOUSE_BUTTON_MASK_RIGHT) != 0:
		camara_yaw_meta -= e.relative.x * 0.006
		tiempo_manual_camara = PAUSA_MANUAL_CAMARA
	elif e is InputEventMouseButton and e.pressed and _en_partida() and not tienda_abierta and not _en_cenital():
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cambiar_zoom(-1.0)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cambiar_zoom(1.0)

## ---------- Cámara ----------

func _camara() -> void:
	camara = Camera3D.new()
	camara.fov = FOV_EXTERIOR
	add_child(camara)
	camara_centro = heroe.position + Vector3(0, 1.2, 0)
	_actualizar_camara(0.0)

## ¿Está Elián dentro de un interior (su casa o la tienda)? Ahí la cámara es cenital.
func _en_cenital() -> bool:
	return _en_casa(heroe.position - CASA) or en_tienda

## El techo y las vigas de cada interior solo se ven desde fuera; en la vista cenital se ocultan.
func _actualizar_techos() -> void:
	var en_casa := _en_casa(heroe.position - CASA)
	for n in techos_casa:
		n.visible = not en_casa
	for n in techos_tienda:
		n.visible = not en_tienda
	# Alrededor de los interiores (cenital) el fondo se ve negro, no verde.
	if suelo_afuera != null and mat_afuera_negro != null:
		suelo_afuera.material_override = mat_afuera_negro if _en_cenital() else mat_afuera
	# En cenital cada persona muestra su dibujo visto desde arriba y se oculta el de pie.
	var cenital := _en_cenital()
	for par in dibujos_cenitales:
		par[0].visible = not cenital
		par[1].visible = cenital

func _actualizar_camara(delta: float) -> void:
	var base := heroe.position
	if delta > 0.0:
		base = heroe.get_global_transform_interpolated().origin
	var cenital := _en_cenital()
	if delta > 0.0:
		camara_cenital = lerpf(camara_cenital, 1.0 if cenital else 0.0, 1.0 - exp(-VEL_CENITAL * delta))
	else:
		camara_cenital = 1.0 if cenital else 0.0
	var pitch := lerpf(PITCH, PITCH_CENITAL, camara_cenital)
	if cenital:
		# Cámara fija por cuarto: el cuarto entero cabe en la pantalla, como un cuarto de muñecas.
		var objetivo := CASA + CENTRO_CENITAL_CASA
		var distancia := CAMARA_CASA_CENITAL
		if en_tienda:
			objetivo = TIENDA_INT + CENTRO_CENITAL_TIENDA
			distancia = CAMARA_TIENDA_CENITAL
		if delta > 0.0:
			camara_centro = camara_centro.lerp(objetivo, 1.0 - exp(-12.0 * delta))
			camara_yaw = lerp_angle(camara_yaw, 0.0, 1.0 - exp(-14.0 * delta))
			camara_dist = lerpf(camara_dist, distancia, 1.0 - exp(-12.0 * delta))
		else:
			camara_centro = objetivo
			camara_yaw = 0.0
			camara_dist = distancia
	else:
		# Exterior: la cámara sigue a Elián y se acerca si un edificio se le cruza.
		var objetivo_ext := base + Vector3(0, 1.2, 0)
		if delta > 0.0:
			camara_centro = camara_centro.lerp(objetivo_ext, 1.0 - exp(-9.0 * delta))
			camara_yaw = lerp_angle(camara_yaw, camara_yaw_meta, 1.0 - exp(-12.0 * delta))
		else:
			camara_centro = objetivo_ext
			camara_yaw = camara_yaw_meta
		var dir_libre := Vector3(sin(camara_yaw) * cos(pitch), sin(pitch), cos(camara_yaw) * cos(pitch))
		var libre := _distancia_libre_camara(camara_centro, dir_libre, camara_dist_meta)
		if delta > 0.0:
			var tasa := 26.0 if libre < camara_dist else 9.0
			camara_dist = lerpf(camara_dist, libre, 1.0 - exp(-tasa * delta))
		else:
			camara_dist = libre
	var dir := Vector3(sin(camara_yaw) * cos(pitch), sin(pitch), cos(camara_yaw) * cos(pitch))
	camara.global_position = camara_centro + dir * camara_dist
	camara.look_at(camara_centro, Vector3.UP)
	camara.fov = lerpf(FOV_EXTERIOR, FOV_CENITAL, camara_cenital)
	_actualizar_techos()
	_actualizar_etiqueta_camara()

## Hasta donde puede llegar la camara sin atravesar un solido (paredes, techos y casas).
func _distancia_libre_camara(origen: Vector3, dir: Vector3, maxima: float) -> float:
	var espacio := get_world_3d().direct_space_state
	var consulta := PhysicsRayQueryParameters3D.create(origen, origen + dir * (maxima + 0.25), CAPA_CAMARA)
	consulta.collide_with_areas = false
	consulta.collide_with_bodies = true
	var golpe := espacio.intersect_ray(consulta)
	if golpe.is_empty():
		return maxima
	return maxf(0.7, origen.distance_to(golpe.position) - 0.3)

func _cambiar_zoom(d: float) -> void:
	camara_dist_meta = clampf(camara_dist_meta + d, DIST_MIN, DIST_MAX)

## ---------- Diálogos y tienda ----------

func _npc_cerca() -> int:
	var mejor := -1
	var mejor_d := 2.4
	for i in gente.size():
		var d: float = gente[i][0].position.distance_to(heroe.position)
		if d < mejor_d:
			mejor_d = d
			mejor = i
	return mejor

func _pulsar_hablar() -> void:
	if not _en_partida() or tienda_abierta or transicion:
		return
	if guion_activo:
		if opciones_abiertas:
			_elegir_opcion(opcion_actual)
		else:
			guion_indice += 1
			_guion_siguiente()
		return
	if hablando:
		if dialogo_npc < 0:
			_cerrar_dialogo()
			return
		var textos: Array = gente[dialogo_npc][2]
		if dialogo_paso + 1 < textos.size():
			dialogo_paso += 1
			_mostrar_dialogo()
		else:
			_cerrar_dialogo()
		return
	if _interaccion_casa():
		return
	if _interaccion_tienda():
		return
	var i := _npc_cerca()
	if i < 0:
		return
	if gente[i][3]:
		_abrir_tienda()
	else:
		dialogo_npc = i
		dialogo_paso = 0
		hablando = true
		_mostrar_dialogo()

func _mostrar_dialogo() -> void:
	var g: Array = gente[dialogo_npc]
	var textos: Array = g[2]
	nombre_dialogo.text = g[1]
	texto_dialogo.text = textos[dialogo_paso]
	var tecla := _primera_tecla("hablar")
	pista_dialogo.text = "%s: cerrar" % tecla if dialogo_paso + 1 >= textos.size() else "%s: continuar" % tecla
	caja_dialogo.visible = true

func _cerrar_dialogo() -> void:
	hablando = false
	dialogo_npc = -1
	dialogo_paso = 0
	caja_dialogo.visible = false

## ---------- Guion de "El inicio" (parte 1) ----------

## Carga un guion de datos/inicio.json: una cola de pasos con quién habla, texto, efectos y opciones.
func _iniciar_guion(clave: String, al_terminar: String) -> void:
	var textos_guion: Dictionary = Comun.inicio()
	var pasos: Array = textos_guion[clave]["pasos"]
	guion_cola = pasos.duplicate(true)
	guion_indice = 0
	guion_final = al_terminar
	guion_clave = clave
	guion_activo = true
	hablando = true
	opciones_abiertas = false
	opciones_actuales = []
	ramas_actuales = []
	caja_opciones.visible = false
	if clave == "encapuchado":
		nodo_encapuchado.visible = true
	_guion_siguiente()

func _guion_siguiente() -> void:
	if guion_indice >= guion_cola.size():
		_terminar_guion()
		return
	var paso: Dictionary = guion_cola[guion_indice]
	var nombre_efecto := str(paso.get("efecto", ""))
	if nombre_efecto != "":
		_aplicar_efecto(nombre_efecto, paso)
	if guion_clave == "encapuchado":
		nodo_encapuchado.visible = guion_indice == 0
	nombre_dialogo.text = str(paso.get("quien", ""))
	nombre_dialogo.add_theme_color_override("font_color", Color("#bcd4e8") if nombre_dialogo.text == "NARRACIÓN" else Color("#ffd36b"))
	texto_dialogo.text = str(paso.get("texto", ""))
	caja_dialogo.visible = true
	if paso.has("opciones"):
		opciones_actuales = paso["opciones"]
		ramas_actuales = paso["ramas"]
		opcion_actual = 0
		opciones_abiertas = true
		_mostrar_opciones()
	else:
		opciones_abiertas = false
		caja_opciones.visible = false
		pista_dialogo.text = "%s: continuar" % _primera_tecla("hablar")

func _aplicar_efecto(nombre_efecto: String, paso: Dictionary) -> void:
	match nombre_efecto:
		"levantarse":
			figura.visible = true
		"luntos":
			luntos = int(paso.get("valor", 20))
			dinero_dado = true
			_actualizar_hud()

func _mostrar_opciones() -> void:
	for hijo in opciones_caja.get_children():
		opciones_caja.remove_child(hijo)
		hijo.queue_free()
	etiquetas_opciones.clear()
	for i in opciones_actuales.size():
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 18)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		opciones_caja.add_child(l)
		etiquetas_opciones.append(l)
	caja_opciones.visible = true
	_pintar_opciones()
	pista_dialogo.text = "↑↓ o W S: elegir · %s: aceptar" % _primera_tecla("hablar")

func _pintar_opciones() -> void:
	for i in etiquetas_opciones.size():
		var l: Label = etiquetas_opciones[i]
		if i == opcion_actual:
			l.text = "› " + str(opciones_actuales[i])
			l.add_theme_color_override("font_color", Color("#ffe38a"))
		else:
			l.text = "  " + str(opciones_actuales[i])
			l.add_theme_color_override("font_color", Color("#cfc6b8"))

func _mover_opcion(d: int) -> void:
	if not opciones_abiertas or opciones_actuales.is_empty():
		return
	opcion_actual = wrapi(opcion_actual + d, 0, opciones_actuales.size())
	_pintar_opciones()

func _elegir_opcion(i: int) -> void:
	if not opciones_abiertas or i < 0 or i >= ramas_actuales.size():
		return
	var rama: Array = ramas_actuales[i]
	opciones_abiertas = false
	caja_opciones.visible = false
	var antes: Array = guion_cola.slice(0, guion_indice + 1)
	var despues: Array = guion_cola.slice(guion_indice + 1)
	guion_cola = antes + rama.duplicate(true) + despues
	guion_indice += 1
	_guion_siguiente()

func _terminar_guion() -> void:
	var clave_terminada := guion_clave
	guion_activo = false
	hablando = false
	opciones_abiertas = false
	guion_clave = ""
	caja_dialogo.visible = false
	caja_opciones.visible = false
	pista_dialogo.text = ""
	match guion_final:
		"bajar":
			etapa = "bajar"
			_poner_mision("Baja a la cocina")
		"cambiar":
			etapa = "cambiar"
			_poner_mision("Ve a tu cuarto y cámbiate")
		"tienda":
			_abrir_tienda()
	guion_final = ""
	if clave_terminada == "encapuchado":
		nodo_encapuchado.visible = false
		encapuchado_visto = true
		_poner_mision("Vuelve a casa con el franger", NOTA_FIN_PARTE_2)

## ---------- La casa de Elián: armario, puerta y misiones ----------

func _cerca_local(l: Vector3, punto: Vector2, radio: float) -> bool:
	return Vector2(l.x, l.z).distance_to(punto) <= radio

func _comprobar_cocina() -> void:
	var l := heroe.position - CASA
	if _en_casa(l) and l.z >= 1.9 and l.z <= 5.5 and _altura_suelo(heroe.position) <= 0.001:
		cocina_vista = true
		_iniciar_guion("cocina", "cambiar")

## Pulsar F: dentro de la casa abre el armario o sale por la puerta; en la calle, entra en casa.
func _interaccion_casa() -> bool:
	var l := heroe.position - CASA
	if _en_casa(l):
		# En la parte 2 (etapa "fuera") la casa se puede visitar: la puerta vuelve a la calle.
		if etapa == "fuera":
			if _cerca_local(l, PUERTA_LOCAL, 1.6):
				_salir_casa_pueblo()
				return true
			return false
		if etapa in ["bajar", "cambiar"] and _cerca_local(l, ARMARIO_LOCAL, 1.6):
			_usar_armario()
			return true
		if etapa in ["bajar", "cambiar", "salir"] and _cerca_local(l, PUERTA_LOCAL, 1.6):
			_usar_puerta()
			return true
		return false
	if _cerca_casa_exterior():
		_entrar_casa_pueblo()
		return true
	return false

## Línea corta dicha por Elián (sin NPC): explica por qué no puede hacer algo todavía.
func _mostrar_linea(quien: String, texto: String) -> void:
	dialogo_npc = -1
	dialogo_paso = 0
	hablando = true
	nombre_dialogo.text = quien
	nombre_dialogo.add_theme_color_override("font_color", Color("#ffd36b"))
	texto_dialogo.text = texto
	pista_dialogo.text = "%s: cerrar" % _primera_tecla("hablar")
	caja_dialogo.visible = true

func _usar_armario() -> void:
	match etapa:
		"bajar":
			_mostrar_linea("Elián", "Todavía no. Primero voy a ver qué quiere mamá.")
		"cambiar":
			_cambiarse_de_ropa()

func _usar_puerta() -> void:
	match etapa:
		"bajar":
			_mostrar_linea("Elián", "Primero voy a ver qué quiere mamá.")
		"cambiar":
			_mostrar_linea("Elián", "Todavía estoy en ropa de dormir. Mamá dijo que me cambie primero.")
		"salir":
			if dinero_dado:
				_salir_de_casa()
			else:
				_iniciar_guion("dinero", "salir")

## Cambiarse de ropa: fundido a negro un instante, ropa de salir y fundido de vuelta.
func _cambiarse_de_ropa() -> void:
	if cambiando_ropa or transicion or etapa != "cambiar":
		return
	cambiando_ropa = true
	transicion = true
	aviso.visible = false
	_fundir_a(1.0, 0.4)
	await get_tree().create_timer(0.4).timeout
	_ropa_heroe("heroe")
	pajama = false
	await get_tree().create_timer(0.25).timeout
	_fundir_a(0.0, 0.5)
	etapa = "salir"
	transicion = false
	cambiando_ropa = false
	_poner_mision("Ve a la tienda y compra un franger")

## Salir de casa: fundido, teletransporte al pueblo y misión de la tienda.
func _salir_de_casa() -> void:
	if transicion or etapa != "salir":
		return
	transicion = true
	aviso.visible = false
	_fundir_a(1.0, 0.4)
	await get_tree().create_timer(0.4).timeout
	_llegar_al_pueblo()
	transicion = false
	_fundir_a(0.0, 0.5)

## Deja al héroe quieto y con la cámara de fábrica (al cambiar de sitio).
func _reiniciar_camara() -> void:
	heroe.velocity = Vector3.ZERO
	esquivando = false
	esquive_espera = 0.0
	direccion_actual = Vector3.ZERO
	direccion_fijada = Vector3.ZERO
	input_fijado = Vector2.ZERO
	camara_yaw_meta = 0.0
	camara_yaw = 0.0
	camara_dist_meta = 9.5
	camara_dist = 9.5
	camara_centro = heroe.position + Vector3(0, 1.2, 0)
	_actualizar_camara(0.0)

func _llegar_al_pueblo() -> void:
	# Sale por la puerta de su casa, en Robledal (no aparece en mitad del pueblo).
	heroe.position = CASA_PUEBLO + Vector3(0, 0, 1.1)
	_reiniciar_camara()
	etapa = "fuera"
	_poner_mision("Ve a la tienda y compra un franger", "Está junto a la plaza: pregunta por el toldo de rayas.")

## ---------- La puerta de la casa de Elián en Robledal (paso A de la parte 3) ----------

## ¿Está Elián en la calle, junto a la puerta de su casa en el pueblo?
func _cerca_casa_exterior() -> bool:
	if en_tienda or etapa != "fuera":
		return false
	var l := heroe.position - CASA_PUEBLO
	return Vector2(l.x, l.z - 1.1).length() <= 1.6

## Entrar a casa desde la calle: fundido corto y teletransporte al interior (con cámara cenital).
func _entrar_casa_pueblo() -> void:
	if transicion or etapa != "fuera" or en_tienda:
		return
	transicion = true
	aviso.visible = false
	_fundir_a(1.0, 0.25)
	await get_tree().create_timer(0.25).timeout
	# Un poco dentro del felpudo de la puerta, mirando a la cocina.
	heroe.position = CASA + Vector3(PUERTA_LOCAL.x, 0.0, PUERTA_LOCAL.y - 0.9)
	_reiniciar_camara()
	transicion = false
	_fundir_a(0.0, 0.3)

## Salir de casa a la calle en la parte 2: vuelve a la puerta de su casa en Robledal.
func _salir_casa_pueblo() -> void:
	if transicion or etapa != "fuera":
		return
	transicion = true
	aviso.visible = false
	_fundir_a(1.0, 0.25)
	await get_tree().create_timer(0.25).timeout
	heroe.position = CASA_PUEBLO + Vector3(0, 0, 1.1)
	_reiniciar_camara()
	transicion = false
	_fundir_a(0.0, 0.3)

## ---------- La tienda de Vellambre (parte 2 de "El inicio") ----------

func _cerca_tienda_exterior() -> bool:
	if en_tienda or etapa != "fuera":
		return false
	var l := heroe.position - TIENDA_POS
	return Vector2(l.x, l.z - TIENDA_PUERTA_LOCAL.y).length() <= 1.6

func _interaccion_tienda() -> bool:
	if en_tienda:
		var lt := heroe.position - TIENDA_INT
		if _cerca_local(lt, TIENDA_ATENDER_LOCAL, 1.9):
			_hablar_isidro()
			return true
		if _cerca_local(lt, TIENDA_SALIDA_LOCAL, 1.2):
			_salir_de_tienda()
			return true
		return false
	if _cerca_tienda_exterior():
		_entrar_tienda()
		return true
	return false

func _hablar_isidro() -> void:
	if franger_comprado:
		_mostrar_linea("ISIDRO", "¡Que aproveche! Y dile a tu madre que la saludo.")
	elif not guion_tienda_visto:
		guion_tienda_visto = true
		_iniciar_guion("tienda", "tienda")
	else:
		_abrir_tienda()

## Entrar a la tienda: fundido corto y teletransporte al interior.
func _entrar_tienda() -> void:
	if transicion or en_tienda:
		return
	transicion = true
	aviso.visible = false
	_fundir_a(1.0, 0.25)
	await get_tree().create_timer(0.25).timeout
	heroe.position = TIENDA_INT + Vector3(0.0, 0.0, 2.1)
	en_tienda = true
	_reiniciar_camara()
	transicion = false
	_fundir_a(0.0, 0.3)

## Salir de la tienda: vuelve a la puerta de fuera; si ya compró el franger, sale el encapuchado.
func _salir_de_tienda() -> void:
	if transicion or not en_tienda:
		return
	transicion = true
	aviso.visible = false
	_fundir_a(1.0, 0.25)
	await get_tree().create_timer(0.25).timeout
	heroe.position = Vector3(TIENDA_POS.x, 0.0, TIENDA_POS.z + 1.15)
	en_tienda = false
	_reiniciar_camara()
	transicion = false
	_fundir_a(0.0, 0.3)
	if franger_comprado and not encapuchado_visto:
		_iniciar_guion("encapuchado", "")

## ---------- Misión, noticia y fundido (interfaz de la parte 1) ----------

func _poner_mision(texto: String, nota := "") -> void:
	if texto == "":
		mision_panel.visible = false
		return
	mision_panel.visible = true
	mision_titulo.text = "¡MISIÓN!"
	mision_texto.text = texto
	mision_nota.text = nota
	mision_nota.visible = nota != ""
	mision_panel.size = Vector2(380, 1)
	mision_tiempo = 1.4
	mision_panel.modulate = Color(1.35, 1.25, 1.05)

func _actualizar_mision(delta: float) -> void:
	if mision_panel == null or not mision_panel.visible:
		return
	if mision_tiempo > 0.0:
		mision_tiempo = maxf(0.0, mision_tiempo - delta)
		var p := clampf(mision_tiempo / 1.4, 0.0, 1.0)
		mision_panel.modulate = Color(1.0 + 0.35 * p, 1.0 + 0.25 * p, 1.0 + 0.05 * p)
		if mision_tiempo <= 0.0:
			mision_panel.modulate = Color.WHITE
			mision_titulo.text = "MISIÓN"

func _mostrar_noticia(texto: String, seg := 6.0) -> void:
	noticia.text = texto
	noticia.visible = true
	noticia_tiempo = seg

func _fundir_a(alpha: float, dur: float) -> void:
	if tween_fundido != null and tween_fundido.is_valid():
		tween_fundido.kill()
	tween_fundido = create_tween()
	tween_fundido.tween_property(fundido, "color:a", alpha, dur)

func _cortar_fundido() -> void:
	if tween_fundido != null and tween_fundido.is_valid():
		tween_fundido.kill()
	if fundido != null:
		fundido.color.a = 0.0

func _abrir_tienda() -> void:
	_cerrar_dialogo()
	tienda_abierta = true
	mensaje_tienda.text = "¿Qué te llevas hoy?"
	_actualizar_tienda()
	panel_tienda.visible = true

func _actualizar_tienda() -> void:
	etiqueta_tienda_luntos.text = "%d" % luntos

func _comprar(indice: int) -> void:
	var item: Dictionary = datos.tienda[indice]
	if str(item.id) == "franger" and int(mochila.get("franger", 0)) > 0:
		mensaje_tienda.text = "Ya tienes tu frasco de franger."
		return
	if luntos >= int(item.precio):
		luntos -= int(item.precio)
		mochila[item.id] = int(mochila.get(item.id, 0)) + 1
		mensaje_tienda.text = "Compraste %s. Quedan %d luntos." % [item.nombre, luntos]
		if str(item.id) == "franger":
			franger_comprado = true
	else:
		mensaje_tienda.text = "No te alcanzan los luntos para %s." % item.nombre
	_actualizar_hud()
	_actualizar_tienda()

func _cerrar_tienda() -> void:
	if not tienda_abierta:
		return
	tienda_abierta = false
	panel_tienda.visible = false
	if en_tienda and franger_comprado and not despedida_vista and _en_partida():
		despedida_vista = true
		_iniciar_guion("tras_franger", "")

func _actualizar_aviso() -> void:
	if not _en_partida() or hablando or tienda_abierta or transicion:
		aviso.visible = false
		return
	var tecla := _primera_tecla("hablar")
	if en_tienda:
		var lt := heroe.position - TIENDA_INT
		if _cerca_local(lt, TIENDA_ATENDER_LOCAL, 1.9):
			aviso.text = "%s: hablar con don Isidro" % tecla
			aviso.visible = true
			return
		if _cerca_local(lt, TIENDA_SALIDA_LOCAL, 1.2):
			aviso.text = "%s: salir de la tienda" % tecla
			aviso.visible = true
			return
		aviso.visible = false
		return
	var l := heroe.position - CASA
	if _en_casa(l) and not guion_activo:
		if etapa in ["bajar", "cambiar"] and _cerca_local(l, ARMARIO_LOCAL, 1.6):
			aviso.text = "%s: abrir el armario" % tecla
			aviso.visible = true
			return
		if etapa in ["bajar", "cambiar", "salir", "fuera"] and _cerca_local(l, PUERTA_LOCAL, 1.6):
			aviso.text = "%s: salir de casa" % tecla
			aviso.visible = true
			return
	if _cerca_casa_exterior():
		aviso.text = "%s: entrar en casa" % tecla
		aviso.visible = true
		return
	if _cerca_tienda_exterior():
		aviso.text = "%s: entrar en la tienda de Vellambre" % tecla
		aviso.visible = true
		return
	var i := _npc_cerca()
	if i < 0:
		aviso.visible = false
		return
	var g: Array = gente[i]
	aviso.text = "%s: hablar con %s" % [tecla, g[1]]
	aviso.visible = true

func _actualizar_hud() -> void:
	etiqueta_luntos.text = "%d" % luntos
	var partes := []
	for item in datos.tienda:
		var n := int(mochila.get(item.id, 0))
		if n > 0:
			partes.append("%s x%d" % [item.corto, n])
	etiqueta_mochila.text = "Mochila: " + ("vacía" if partes.is_empty() else " · ".join(partes))
## ---------- Interfaz ----------

func _estilo_caja() -> StyleBoxFlat:
	var e := StyleBoxFlat.new()
	e.bg_color = Color(0.07, 0.06, 0.11, 0.94)
	e.border_color = Color("#e8c97a")
	e.set_border_width_all(2)
	e.set_corner_radius_all(8)
	e.content_margin_left = 16
	e.content_margin_right = 16
	e.content_margin_top = 12
	e.content_margin_bottom = 12
	return e

func _texto_hud(l: Label, tam: int, color: Color) -> void:
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_constant_override("outline_size", 5)

func _boton_menu(texto: String, accion: Callable, ancho := 320.0) -> Button:
	var b := Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(ancho, 46)
	b.add_theme_font_size_override("font_size", 21)
	b.pressed.connect(accion)
	return b

func _interfaz() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(raiz)

	etiqueta_ayuda = Label.new()
	_texto_hud(etiqueta_ayuda, 14, Color("#fff6dc"))
	etiqueta_ayuda.position = Vector2(16, 124)
	raiz.add_child(etiqueta_ayuda)

	# Dinero: el número con la moneda (lunto de cobre) al lado, arriba a la derecha.
	var caja_luntos := HBoxContainer.new()
	caja_luntos.alignment = BoxContainer.ALIGNMENT_END
	caja_luntos.add_theme_constant_override("separation", 6)
	caja_luntos.anchor_left = 1.0
	caja_luntos.anchor_right = 1.0
	caja_luntos.offset_left = -420
	caja_luntos.offset_right = -16
	caja_luntos.offset_top = 8
	caja_luntos.offset_bottom = 40
	caja_luntos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(caja_luntos)
	icono_luntos = TextureRect.new()
	icono_luntos.texture = load("res://arte/ui/monedas/lunto_cobre.png")
	icono_luntos.custom_minimum_size = Vector2(28, 28)
	icono_luntos.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono_luntos.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono_luntos.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icono_luntos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja_luntos.add_child(icono_luntos)
	etiqueta_luntos = Label.new()
	_texto_hud(etiqueta_luntos, 20, Color("#ffe38a"))
	etiqueta_luntos.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiqueta_luntos.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	etiqueta_luntos.text = "0"
	caja_luntos.add_child(etiqueta_luntos)

	etiqueta_mochila = Label.new()
	_texto_hud(etiqueta_mochila, 15, Color("#f1e7cf"))
	etiqueta_mochila.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	etiqueta_mochila.anchor_left = 1.0
	etiqueta_mochila.anchor_right = 1.0
	etiqueta_mochila.offset_left = -560
	etiqueta_mochila.offset_right = -16
	etiqueta_mochila.offset_top = 40
	etiqueta_mochila.offset_bottom = 62
	raiz.add_child(etiqueta_mochila)

	etiqueta_camara = Label.new()
	_texto_hud(etiqueta_camara, 14, Color("#cfe3ff"))
	etiqueta_camara.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	etiqueta_camara.anchor_left = 1.0
	etiqueta_camara.anchor_right = 1.0
	etiqueta_camara.offset_left = -420
	etiqueta_camara.offset_right = -16
	etiqueta_camara.offset_top = 64
	etiqueta_camara.offset_bottom = 86
	raiz.add_child(etiqueta_camara)

	aviso = Label.new()
	_texto_hud(aviso, 18, Color("#fff6dc"))
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.anchor_left = 0.5
	aviso.anchor_right = 0.5
	aviso.anchor_top = 1.0
	aviso.anchor_bottom = 1.0
	aviso.offset_left = -320
	aviso.offset_right = 320
	aviso.offset_top = -212
	aviso.offset_bottom = -180
	aviso.visible = false
	raiz.add_child(aviso)

	caja_dialogo = PanelContainer.new()
	caja_dialogo.anchor_left = 0.5
	caja_dialogo.anchor_right = 0.5
	caja_dialogo.anchor_top = 1.0
	caja_dialogo.anchor_bottom = 1.0
	caja_dialogo.offset_left = -380
	caja_dialogo.offset_right = 380
	caja_dialogo.offset_top = -176
	caja_dialogo.offset_bottom = -24
	caja_dialogo.add_theme_stylebox_override("panel", _estilo_caja())
	caja_dialogo.visible = false
	raiz.add_child(caja_dialogo)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	caja_dialogo.add_child(vb)
	nombre_dialogo = Label.new()
	nombre_dialogo.add_theme_font_size_override("font_size", 18)
	nombre_dialogo.add_theme_color_override("font_color", Color("#ffd36b"))
	vb.add_child(nombre_dialogo)
	texto_dialogo = Label.new()
	texto_dialogo.add_theme_font_size_override("font_size", 18)
	texto_dialogo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_dialogo.custom_minimum_size = Vector2(0, 52)
	texto_dialogo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(texto_dialogo)
	pista_dialogo = Label.new()
	pista_dialogo.add_theme_font_size_override("font_size", 13)
	pista_dialogo.add_theme_color_override("font_color", Color("#b9b2a4"))
	pista_dialogo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(pista_dialogo)

	panel_tienda = PanelContainer.new()
	panel_tienda.anchor_left = 0.5
	panel_tienda.anchor_right = 0.5
	panel_tienda.anchor_top = 0.5
	panel_tienda.anchor_bottom = 0.5
	panel_tienda.offset_left = -310
	panel_tienda.offset_right = 310
	panel_tienda.offset_top = -205
	panel_tienda.offset_bottom = 205
	panel_tienda.add_theme_stylebox_override("panel", _estilo_caja())
	panel_tienda.visible = false
	raiz.add_child(panel_tienda)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel_tienda.add_child(v)
	titulo_tienda = Label.new()
	titulo_tienda.text = "Tienda de Vellambre"
	titulo_tienda.add_theme_font_size_override("font_size", 22)
	titulo_tienda.add_theme_color_override("font_color", Color("#ffd36b"))
	titulo_tienda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(titulo_tienda)
	var fila_luntos := HBoxContainer.new()
	fila_luntos.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_luntos.add_theme_constant_override("separation", 6)
	v.add_child(fila_luntos)
	icono_tienda_luntos = TextureRect.new()
	icono_tienda_luntos.texture = load("res://arte/ui/monedas/lunto_cobre.png")
	icono_tienda_luntos.custom_minimum_size = Vector2(24, 24)
	icono_tienda_luntos.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono_tienda_luntos.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono_tienda_luntos.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila_luntos.add_child(icono_tienda_luntos)
	etiqueta_tienda_luntos = Label.new()
	etiqueta_tienda_luntos.add_theme_font_size_override("font_size", 17)
	etiqueta_tienda_luntos.add_theme_color_override("font_color", Color("#ffe38a"))
	etiqueta_tienda_luntos.text = "0"
	fila_luntos.add_child(etiqueta_tienda_luntos)
	for i in datos.tienda.size():
		var item: Dictionary = datos.tienda[i]
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 12)
		var nom := Label.new()
		nom.text = "%s — %d luntos" % [item.nombre, int(item.precio)]
		nom.add_theme_font_size_override("font_size", 17)
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(nom)
		var b := Button.new()
		b.text = "Comprar"
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(110, 36)
		b.pressed.connect(_comprar.bind(i))
		fila.add_child(b)
		v.add_child(fila)
	mensaje_tienda = Label.new()
	mensaje_tienda.text = "¿Qué te llevas hoy?"
	mensaje_tienda.add_theme_font_size_override("font_size", 15)
	mensaje_tienda.add_theme_color_override("font_color", Color("#f1e7cf"))
	mensaje_tienda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mensaje_tienda.custom_minimum_size = Vector2(0, 44)
	v.add_child(mensaje_tienda)
	var cerrar := Button.new()
	cerrar.text = "Cerrar (Esc)"
	cerrar.focus_mode = Control.FOCUS_NONE
	cerrar.custom_minimum_size = Vector2(150, 36)
	cerrar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cerrar.pressed.connect(_cerrar_tienda)
	v.add_child(cerrar)

	# --- Opciones de diálogo (parte 1): justo encima de la caja de diálogo ---
	caja_opciones = PanelContainer.new()
	caja_opciones.anchor_left = 0.5
	caja_opciones.anchor_right = 0.5
	caja_opciones.anchor_top = 1.0
	caja_opciones.anchor_bottom = 1.0
	caja_opciones.offset_left = -380
	caja_opciones.offset_right = 380
	caja_opciones.offset_top = -286
	caja_opciones.offset_bottom = -182
	caja_opciones.add_theme_stylebox_override("panel", _estilo_caja())
	caja_opciones.visible = false
	raiz.add_child(caja_opciones)
	opciones_caja = VBoxContainer.new()
	opciones_caja.add_theme_constant_override("separation", 6)
	opciones_caja.alignment = BoxContainer.ALIGNMENT_CENTER
	caja_opciones.add_child(opciones_caja)

	# --- Misión arriba a la izquierda ---
	mision_panel = PanelContainer.new()
	mision_panel.position = Vector2(16, 10)
	mision_panel.size = Vector2(380, 1)
	var estilo_mision := _estilo_caja()
	estilo_mision.content_margin_left = 12
	estilo_mision.content_margin_right = 12
	estilo_mision.content_margin_top = 8
	estilo_mision.content_margin_bottom = 8
	estilo_mision.bg_color = Color(0.07, 0.06, 0.11, 0.86)
	mision_panel.add_theme_stylebox_override("panel", estilo_mision)
	mision_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mision_panel.visible = false
	raiz.add_child(mision_panel)
	var vm := VBoxContainer.new()
	vm.add_theme_constant_override("separation", 2)
	vm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mision_panel.add_child(vm)
	mision_titulo = Label.new()
	mision_titulo.text = "MISIÓN"
	mision_titulo.add_theme_font_size_override("font_size", 13)
	mision_titulo.add_theme_color_override("font_color", Color("#ffd36b"))
	mision_titulo.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	mision_titulo.add_theme_constant_override("outline_size", 4)
	vm.add_child(mision_titulo)
	mision_texto = Label.new()
	mision_texto.add_theme_font_size_override("font_size", 18)
	mision_texto.add_theme_color_override("font_color", Color("#fff6dc"))
	mision_texto.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	mision_texto.add_theme_constant_override("outline_size", 4)
	mision_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mision_texto.custom_minimum_size = Vector2(340, 0)
	vm.add_child(mision_texto)
	mision_nota = Label.new()
	mision_nota.add_theme_font_size_override("font_size", 13)
	mision_nota.add_theme_color_override("font_color", Color("#cfc6b8"))
	mision_nota.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mision_nota.custom_minimum_size = Vector2(340, 0)
	mision_nota.visible = false
	vm.add_child(mision_nota)

	# --- Noticia temporal arriba en el centro ---
	noticia = Label.new()
	_texto_hud(noticia, 20, Color("#ffe38a"))
	noticia.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	noticia.anchor_left = 0.5
	noticia.anchor_right = 0.5
	noticia.offset_left = -430
	noticia.offset_right = 430
	noticia.offset_top = 18
	noticia.offset_bottom = 84
	noticia.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	noticia.visible = false
	raiz.add_child(noticia)

	_crear_menus(raiz)

	# --- Fundido a negro (encima de todo) ---
	fundido = ColorRect.new()
	fundido.color = Color(0, 0, 0, 0)
	fundido.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundido.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(fundido)

func _crear_menus(raiz: Control) -> void:
	# ---- Menú principal (estilo juegos de PC) ----
	menu_principal = ColorRect.new()
	menu_principal.color = Color(0.04, 0.03, 0.09, 0.82)
	menu_principal.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_principal.mouse_filter = Control.MOUSE_FILTER_STOP
	raiz.add_child(menu_principal)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_principal.add_child(centro)
	var caja := PanelContainer.new()
	caja.add_theme_stylebox_override("panel", _estilo_caja())
	centro.add_child(caja)
	var vm := VBoxContainer.new()
	vm.add_theme_constant_override("separation", 12)
	caja.add_child(vm)
	var titulo := Label.new()
	titulo.text = "BEYOND THE CROWN"
	titulo.add_theme_font_size_override("font_size", 44)
	titulo.add_theme_color_override("font_color", Color("#ffd36b"))
	titulo.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	titulo.add_theme_constant_override("outline_size", 8)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vm.add_child(titulo)
	var sub := Label.new()
	sub.text = "Laboratorio 0.1 · prueba (no es el juego final)"
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", Color("#cfc6b8"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vm.add_child(sub)
	var hueco := Control.new()
	hueco.custom_minimum_size = Vector2(0, 10)
	vm.add_child(hueco)
	b_jugar = _boton_menu("Jugar", _empezar_partida)
	vm.add_child(b_jugar)
	b_controles_menu = _boton_menu("Controles", _abrir_controles.bind("principal"))
	vm.add_child(b_controles_menu)
	b_salir = _boton_menu("Salir", _salir)
	vm.add_child(b_salir)

	# ---- Menú de pausa ----
	menu_pausa = ColorRect.new()
	menu_pausa.color = Color(0.02, 0.02, 0.05, 0.55)
	menu_pausa.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_pausa.mouse_filter = Control.MOUSE_FILTER_STOP
	raiz.add_child(menu_pausa)
	var centro_p := CenterContainer.new()
	centro_p.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_pausa.add_child(centro_p)
	var caja_p := PanelContainer.new()
	caja_p.add_theme_stylebox_override("panel", _estilo_caja())
	centro_p.add_child(caja_p)
	var vp := VBoxContainer.new()
	vp.add_theme_constant_override("separation", 10)
	caja_p.add_child(vp)
	var titulo_p := Label.new()
	titulo_p.text = "Pausa"
	titulo_p.add_theme_font_size_override("font_size", 30)
	titulo_p.add_theme_color_override("font_color", Color("#ffd36b"))
	titulo_p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vp.add_child(titulo_p)
	b_reanudar = _boton_menu("Reanudar", _cerrar_pausa)
	vp.add_child(b_reanudar)
	b_controles_pausa = _boton_menu("Controles", _abrir_controles.bind("pausa"))
	vp.add_child(b_controles_pausa)
	b_menu_inicio = _boton_menu("Volver al menú principal", _volver_al_menu_principal)
	vp.add_child(b_menu_inicio)
	b_salir_pausa = _boton_menu("Salir", _salir)
	vp.add_child(b_salir_pausa)
	menu_pausa.visible = false

	# ---- Menú de controles (se pueden cambiar teclas y botones) ----
	menu_controles = ColorRect.new()
	menu_controles.color = Color(0.02, 0.02, 0.05, 0.72)
	menu_controles.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_controles.mouse_filter = Control.MOUSE_FILTER_STOP
	raiz.add_child(menu_controles)
	var centro_c := CenterContainer.new()
	centro_c.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_controles.add_child(centro_c)
	var caja_c := PanelContainer.new()
	caja_c.add_theme_stylebox_override("panel", _estilo_caja())
	centro_c.add_child(caja_c)
	var vc := VBoxContainer.new()
	vc.add_theme_constant_override("separation", 6)
	caja_c.add_child(vc)
	var titulo_c := Label.new()
	titulo_c.text = "Controles"
	titulo_c.add_theme_font_size_override("font_size", 28)
	titulo_c.add_theme_color_override("font_color", Color("#ffd36b"))
	titulo_c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vc.add_child(titulo_c)
	pista_controles = Label.new()
	pista_controles.text = "Elige una acción y pulsa una tecla o un botón del mando. Esc cancela."
	pista_controles.add_theme_font_size_override("font_size", 14)
	pista_controles.add_theme_color_override("font_color", Color("#cfc6b8"))
	pista_controles.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vc.add_child(pista_controles)
	for par in ACCIONES_CONTROLES:
		var accion: String = par[0]
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 12)
		var nom := Label.new()
		nom.text = par[1]
		nom.add_theme_font_size_override("font_size", 16)
		nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(nom)
		var b := Button.new()
		b.text = ""
		b.custom_minimum_size = Vector2(380, 34)
		b.add_theme_font_size_override("font_size", 15)
		b.pressed.connect(_empezar_rebind.bind(accion))
		fila.add_child(b)
		botones_controles[accion] = b
		vc.add_child(fila)
	var fila_botones := HBoxContainer.new()
	fila_botones.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_botones.add_theme_constant_override("separation", 12)
	b_restablecer = _boton_menu("Restablecer", _restablecer_controles, 190.0)
	b_restablecer.custom_minimum_size = Vector2(190, 40)
	fila_botones.add_child(b_restablecer)
	b_volver_controles = _boton_menu("Volver", _cerrar_controles, 150.0)
	b_volver_controles.custom_minimum_size = Vector2(150, 40)
	fila_botones.add_child(b_volver_controles)
	vc.add_child(fila_botones)
	menu_controles.visible = false

## ---------- Menús: abrir, cerrar y cambiar de pantalla ----------

func _mostrar_menu_principal() -> void:
	en_menu_principal = true
	pausa_abierta = false
	controles_abierto = false
	esperando_accion = ""
	menu_pausa.visible = false
	menu_controles.visible = false
	menu_principal.visible = true
	b_jugar.grab_focus.call_deferred()

func _empezar_partida() -> void:
	en_menu_principal = false
	pausa_abierta = false
	controles_abierto = false
	esperando_accion = ""
	menu_principal.visible = false
	menu_pausa.visible = false
	menu_controles.visible = false
	get_viewport().gui_release_focus()
	_iniciar_parte_1()

## Prepara "El inicio": Elián dormido en su cuarto, pantalla negra que se aclara y el guion.
func _iniciar_parte_1() -> void:
	etapa = "despertar"
	pajama = true
	figura.visible = false
	_ropa_heroe("heroe_dormir")
	esquivando = false
	esquive_espera = 0.0
	direccion_actual = Vector3.ZERO
	direccion_fijada = Vector3.ZERO
	input_fijado = Vector2.ZERO
	heroe.velocity = Vector3.ZERO
	heroe.position = CASA + Vector3(CAMA_LOCAL.x, LOFT_ALTURA, CAMA_LOCAL.y)
	camara_yaw_meta = 0.0
	camara_yaw = 0.0
	camara_dist_meta = 9.5
	camara_dist = 9.5
	camara_centro = heroe.position + Vector3(0, 1.2, 0)
	_actualizar_camara(0.0)
	luntos = 0
	for item in datos.tienda:
		mochila[item.id] = 0
	cocina_vista = false
	cambiando_ropa = false
	transicion = false
	guion_clave = ""
	dinero_dado = false
	en_tienda = false
	guion_tienda_visto = false
	franger_comprado = false
	despedida_vista = false
	encapuchado_visto = false
	nodo_encapuchado.visible = false
	noticia.visible = false
	noticia_tiempo = 0.0
	aviso.visible = false
	mision_panel.visible = false
	hablando = false
	guion_activo = false
	opciones_abiertas = false
	if tween_fundido != null and tween_fundido.is_valid():
		tween_fundido.kill()
	fundido.color.a = 1.0
	_actualizar_hud()
	_fundir_a(0.0, 0.9)
	_iniciar_guion("despertar", "bajar")

## Deja el laboratorio en el pueblo, como antes de la parte 1 (pruebas y capturas antiguas).
func _modo_pueblo() -> void:
	etapa = "fuera"
	pajama = false
	figura.visible = true
	_ropa_heroe("heroe")
	hablando = false
	guion_activo = false
	opciones_abiertas = false
	dialogo_npc = -1
	caja_dialogo.visible = false
	caja_opciones.visible = false
	cambiando_ropa = false
	transicion = false
	esquivando = false
	esquive_espera = 0.0
	direccion_actual = Vector3.ZERO
	direccion_fijada = Vector3.ZERO
	input_fijado = Vector2.ZERO
	heroe.velocity = Vector3.ZERO
	heroe.position = Vector3(datos.inicio.x, 0, datos.inicio.y)
	luntos = int(datos.get("luntos_iniciales", 30))
	for item in datos.tienda:
		mochila[item.id] = 0
	guion_clave = ""
	dinero_dado = false
	en_tienda = false
	guion_tienda_visto = false
	franger_comprado = false
	despedida_vista = false
	encapuchado_visto = false
	nodo_encapuchado.visible = false
	noticia.visible = false
	noticia_tiempo = 0.0
	aviso.visible = false
	mision_panel.visible = false
	_cortar_fundido()
	_reiniciar_camara()
	_actualizar_hud()

func _abrir_pausa() -> void:
	if not _en_partida() or hablando or tienda_abierta or pausa_abierta or transicion:
		return
	pausa_abierta = true
	menu_pausa.visible = true
	b_reanudar.grab_focus.call_deferred()

func _cerrar_pausa() -> void:
	pausa_abierta = false
	menu_pausa.visible = false
	get_viewport().gui_release_focus()

func _volver_al_menu_principal() -> void:
	if hablando:
		_cerrar_dialogo()
	if tienda_abierta:
		_cerrar_tienda()
	_modo_pueblo()
	_mostrar_menu_principal()

func _abrir_controles(origen: String) -> void:
	controles_origen = origen
	controles_abierto = true
	esperando_accion = ""
	menu_principal.visible = false
	menu_pausa.visible = false
	menu_controles.visible = true
	pista_controles.text = "Elige una acción y pulsa una tecla o un botón del mando. Esc cancela."
	b_volver_controles.grab_focus.call_deferred()

func _cerrar_controles() -> void:
	esperando_accion = ""
	controles_abierto = false
	menu_controles.visible = false
	_actualizar_botones_controles()
	get_viewport().gui_release_focus()
	if controles_origen == "pausa":
		menu_pausa.visible = true
		pausa_abierta = true
		b_reanudar.grab_focus.call_deferred()
	else:
		en_menu_principal = true
		menu_principal.visible = true
		b_jugar.grab_focus.call_deferred()

func _salir() -> void:
	get_tree().quit()

## ---------- Controles que se pueden cambiar ----------

func _nombre_accion(accion: String) -> String:
	for par in ACCIONES_CONTROLES:
		if par[0] == accion:
			return par[1]
	return accion

func _nombre_tecla(codigo: int) -> String:
	match codigo:
		KEY_SPACE:
			return "Espacio"
		KEY_ESCAPE:
			return "Esc"
		KEY_ENTER:
			return "Enter"
		KEY_KP_ENTER:
			return "Enter (num)"
		KEY_TAB:
			return "Tab"
		KEY_BACKSPACE:
			return "Retroceso"
		KEY_DELETE:
			return "Supr"
		KEY_UP:
			return "↑"
		KEY_DOWN:
			return "↓"
		KEY_LEFT:
			return "←"
		KEY_RIGHT:
			return "→"
		KEY_SHIFT:
			return "Shift"
		KEY_CTRL:
			return "Ctrl"
		KEY_ALT:
			return "Alt"
	return OS.get_keycode_string(codigo)

func _nombre_evento(ev: InputEvent) -> String:
	if ev is InputEventKey:
		var codigo := int(ev.physical_keycode) if ev.physical_keycode != 0 else int(ev.keycode)
		return _nombre_tecla(codigo)
	if ev is InputEventJoypadButton:
		return "Mando: " + str(NOMBRES_BOTONES.get(int(ev.button_index), "Botón %d" % int(ev.button_index)))
	if ev is InputEventJoypadMotion:
		var eje := int(ev.axis)
		var positivo: bool = ev.axis_value >= 0.0
		match eje:
			0:
				return "Mando: Stick izq " + ("→" if positivo else "←")
			1:
				return "Mando: Stick izq " + ("↓" if positivo else "↑")
			2:
				return "Mando: Stick der " + ("→" if positivo else "←")
			3:
				return "Mando: Stick der " + ("↓" if positivo else "↑")
			4:
				return "Mando: LT"
			5:
				return "Mando: RT"
		return "Mando: eje %d" % eje
	return "?"

func _texto_accion(accion: String) -> String:
	var partes := []
	for ev in InputMap.action_get_events(accion):
		partes.append(_nombre_evento(ev))
	return " / ".join(partes) if not partes.is_empty() else "(sin asignar)"

func _primera_tecla(accion: String) -> String:
	for ev in InputMap.action_get_events(accion):
		if ev is InputEventKey:
			return _nombre_evento(ev)
	var todos := InputMap.action_get_events(accion)
	return _nombre_evento(todos[0]) if todos.size() > 0 else "?"

func _actualizar_ayuda() -> void:
	if etiqueta_ayuda == null:
		return
	etiqueta_ayuda.text = "Beyond the Crown · Laboratorio 0.1 (prueba)\n%s %s %s %s: mover (según la cámara) · %s: esquivar · %s/%s: girar cámara · clic derecho: girar · rueda: zoom · %s: cámara libre/sigue · %s: hablar · Esc: pausa" % [
		_primera_tecla("arriba"), _primera_tecla("abajo"), _primera_tecla("izquierda"), _primera_tecla("derecha"),
		_primera_tecla("esquivar"), _primera_tecla("camara_izq"), _primera_tecla("camara_der"),
		_primera_tecla("cambiar_camara"), _primera_tecla("hablar")]

func _actualizar_botones_controles() -> void:
	for par in ACCIONES_CONTROLES:
		var accion: String = par[0]
		if not botones_controles.has(accion):
			continue
		var b: Button = botones_controles[accion]
		if accion == esperando_accion:
			b.text = "Pulsa tecla o botón… (Esc cancela)"
		else:
			b.text = _texto_accion(accion)
	_actualizar_ayuda()

func _guardar_defectos() -> void:
	eventos_defecto.clear()
	for par in ACCIONES_CONTROLES:
		var accion: String = par[0]
		var copia := []
		for ev in InputMap.action_get_events(accion):
			copia.append(ev.duplicate())
		eventos_defecto[accion] = copia

func _aplicar_defectos() -> void:
	for par in ACCIONES_CONTROLES:
		var accion: String = par[0]
		InputMap.action_erase_events(accion)
		for ev in eventos_defecto[accion]:
			InputMap.action_add_event(accion, ev.duplicate())

func _restablecer_controles() -> void:
	esperando_accion = ""
	_aplicar_defectos()
	_guardar_controles()
	_actualizar_botones_controles()
	pista_controles.text = "Controles restablecidos."

func _codificar_eventos(eventos: Array) -> Array:
	var salida := []
	for ev in eventos:
		if ev is InputEventKey:
			salida.append({"t": "tecla", "codigo": int(ev.physical_keycode) if ev.physical_keycode != 0 else int(ev.keycode)})
		elif ev is InputEventJoypadButton:
			salida.append({"t": "boton", "indice": int(ev.button_index)})
		elif ev is InputEventJoypadMotion:
			salida.append({"t": "eje", "eje": int(ev.axis), "valor": 1.0 if ev.axis_value >= 0.0 else -1.0})
	return salida

func _decodificar_evento(d: Dictionary) -> InputEvent:
	match str(d.get("t", "")):
		"tecla":
			var ev := InputEventKey.new()
			ev.set("physical_keycode", int(d.get("codigo", 0)))
			return ev
		"boton":
			var ev := InputEventJoypadButton.new()
			ev.set("button_index", int(d.get("indice", 0)))
			return ev
		"eje":
			var ev := InputEventJoypadMotion.new()
			ev.set("axis", int(d.get("eje", 0)))
			ev.axis_value = float(d.get("valor", 1.0))
			return ev
	return null

func _guardar_controles() -> void:
	var cfg := ConfigFile.new()
	for par in ACCIONES_CONTROLES:
		var accion: String = par[0]
		cfg.set_value("controles", accion, _codificar_eventos(InputMap.action_get_events(accion)))
	cfg.save(ruta_controles)

func _cargar_controles() -> void:
	if not FileAccess.file_exists(ruta_controles):
		return
	var cfg := ConfigFile.new()
	if cfg.load(ruta_controles) != OK:
		return
	for par in ACCIONES_CONTROLES:
		var accion: String = par[0]
		var guardado = cfg.get_value("controles", accion, null)
		if not (guardado is Array) or guardado.is_empty():
			continue
		var nuevos := []
		for d in guardado:
			if d is Dictionary:
				var ev := _decodificar_evento(d)
				if ev != null:
					nuevos.append(ev)
		if nuevos.is_empty():
			continue
		InputMap.action_erase_events(accion)
		for ev in nuevos:
			InputMap.action_add_event(accion, ev)

func _empezar_rebind(accion: String) -> void:
	esperando_accion = accion
	get_viewport().gui_release_focus()
	_actualizar_botones_controles()
	pista_controles.text = "Pulsa una tecla o un botón del mando para «%s». Esc cancela." % _nombre_accion(accion)

func _cancelar_rebind() -> void:
	esperando_accion = ""
	_actualizar_botones_controles()
	pista_controles.text = "Cambio cancelado."

func _reemplazar_tecla(accion: String, ev: InputEventKey) -> void:
	var conservar := []
	for viejo in InputMap.action_get_events(accion):
		if not (viejo is InputEventKey):
			conservar.append(viejo)
	InputMap.action_erase_events(accion)
	InputMap.action_add_event(accion, ev)
	for viejo in conservar:
		InputMap.action_add_event(accion, viejo)

func _reemplazar_mando(accion: String, ev: InputEvent) -> void:
	var conservar := []
	for viejo in InputMap.action_get_events(accion):
		if viejo is InputEventKey:
			conservar.append(viejo)
	InputMap.action_erase_events(accion)
	for viejo in conservar:
		InputMap.action_add_event(accion, viejo)
	InputMap.action_add_event(accion, ev)

func _asignar_tecla(accion: String, e: InputEventKey) -> void:
	var codigo := int(e.physical_keycode) if e.physical_keycode != 0 else int(e.keycode)
	if codigo == 0:
		return
	var ev := InputEventKey.new()
	ev.set("physical_keycode", codigo)
	_reemplazar_tecla(accion, ev)
	esperando_accion = ""
	_guardar_controles()
	_actualizar_botones_controles()
	pista_controles.text = "«%s» ahora usa %s." % [_nombre_accion(accion), _nombre_evento(ev)]

func _asignar_boton(accion: String, indice: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.set("button_index", indice)
	_reemplazar_mando(accion, ev)
	esperando_accion = ""
	_guardar_controles()
	_actualizar_botones_controles()
	pista_controles.text = "«%s» ahora usa %s." % [_nombre_accion(accion), _nombre_evento(ev)]

func _asignar_eje(accion: String, eje: int, valor: float) -> void:
	var ev := InputEventJoypadMotion.new()
	ev.set("axis", eje)
	ev.axis_value = valor
	_reemplazar_mando(accion, ev)
	esperando_accion = ""
	_guardar_controles()
	_actualizar_botones_controles()
	pista_controles.text = "«%s» ahora usa %s." % [_nombre_accion(accion), _nombre_evento(ev)]
## ---------- El mundo ----------

func _ambiente() -> void:
	var env := Environment.new()
	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color("#3f7fd0")
	cielo.sky_horizon_color = Color("#bfe2f2")
	cielo.ground_horizon_color = Color("#9fc6a0")
	cielo.ground_bottom_color = Color("#2f6b26")
	var sky := Sky.new()
	sky.sky_material = cielo
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.glow_enabled = true
	env.glow_intensity = 0.3
	env.glow_hdr_threshold = 0.95
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-52, -30, 0)
	sol.light_color = Color("#fff1d6")
	sol.light_energy = 0.9
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 45
	add_child(sol)

## Material de ESTRUCTURA: suave (linear) para que las casas se vean más limpias.
func _mat(ruta: String, repetir: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(ruta)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.texture_repeat = repetir
	return m

func _suelo() -> void:
	var suelo := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(datos.ancho, datos.alto)
	suelo.mesh = plano
	suelo.position = Vector3(datos.ancho / 2.0, 0, datos.alto / 2.0)
	suelo.material_override = _mat("res://arte/suelo.png", false)
	add_child(suelo)
	suelo_afuera = MeshInstance3D.new()
	var grande := PlaneMesh.new()
	grande.size = Vector2(520, 340)
	suelo_afuera.mesh = grande
	suelo_afuera.position = Vector3(100, -0.02, 17)
	mat_afuera = StandardMaterial3D.new()
	mat_afuera.albedo_color = COLOR_AFUERA
	# El negro de la vista cenital va sin luz (si no, el brillo lo deja azulado).
	mat_afuera_negro = StandardMaterial3D.new()
	mat_afuera_negro.albedo_color = COLOR_AFUERA_CENITAL
	mat_afuera_negro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	suelo_afuera.material_override = mat_afuera
	add_child(suelo_afuera)

func _casa(c: Dictionary) -> void:
	var ancho := 8.0
	var fondo := 6.0
	var alto := 3.5
	var pico := 2.4
	var tipo: Array = MUROS[c.modelo]
	var mat_muro := _mat("res://arte/texturas/muro_%s.png" % tipo[0], true)
	var mat_techo := _mat("res://arte/texturas/techo_%s.png" % tipo[1], true)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x0 := -ancho / 2.0
	var x1 := ancho / 2.0
	var z0 := -fondo
	var z1 := 0.0
	_cara(st, [Vector3(x0, 0, z1), Vector3(x1, 0, z1), Vector3(x1, alto, z1), Vector3(x0, alto, z1)], ancho / 6.0)
	_cara(st, [Vector3(x1, 0, z0), Vector3(x0, 0, z0), Vector3(x0, alto, z0), Vector3(x1, alto, z0)], ancho / 6.0)
	_cara(st, [Vector3(x0, 0, z0), Vector3(x0, 0, z1), Vector3(x0, alto, z1), Vector3(x0, alto, z0)], fondo / 6.0)
	_cara(st, [Vector3(x1, 0, z1), Vector3(x1, 0, z0), Vector3(x1, alto, z0), Vector3(x1, alto, z1)], fondo / 6.0)
	for z in [z1, z0]:
		var a := Vector3(x0, alto, z)
		var b := Vector3(x1, alto, z)
		var p := Vector3(0, alto + pico, z)
		if z == z0:
			var tmp := a
			a = b
			b = tmp
		for v in [[a, Vector2(0, 0.25)], [p, Vector2(ancho / 12.0, 0.05)], [b, Vector2(ancho / 6.0, 0.25)]]:
			st.set_uv(v[1])
			st.add_vertex(v[0])
	st.generate_normals()
	var muros := st.commit()
	var techo := SurfaceTool.new()
	techo.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vuelo := 0.45
	var cima_a := Vector3(0, alto + pico, z1 + vuelo)
	var cima_b := Vector3(0, alto + pico, z0 - vuelo)
	for lado in [-1.0, 1.0]:
		var alero_a := Vector3(lado * (x1 + vuelo), alto - 0.25, z1 + vuelo)
		var alero_b := Vector3(lado * (x1 + vuelo), alto - 0.25, z0 - vuelo)
		var largo := cima_a.distance_to(alero_a) / 2.0
		var hondo := (fondo + vuelo * 2) / 2.0
		var q := [cima_a, alero_a, alero_b, cima_b] if lado > 0 else [alero_a, cima_a, cima_b, alero_b]
		var uv := [Vector2(0, 0), Vector2(largo, 0), Vector2(largo, hondo), Vector2(0, hondo)] if lado > 0 else [Vector2(largo, 0), Vector2(0, 0), Vector2(0, hondo), Vector2(largo, hondo)]
		for i in [0, 2, 1, 0, 3, 2]:
			techo.set_uv(uv[i])
			techo.add_vertex(q[i])
	techo.generate_normals()
	techo.commit(muros)
	muros.surface_set_material(0, mat_muro)
	muros.surface_set_material(1, mat_techo)
	var casa := MeshInstance3D.new()
	casa.mesh = muros
	casa.position = Vector3(c.x, 0, c.y)
	add_child(casa)
	_calco(casa, "puerta", Vector3(0, 0, 0.03), true)
	_calco(casa, "ventana", Vector3(-2.3, 1.5, 0.03), false)
	_calco(casa, "ventana", Vector3(2.3, 1.5, 0.03), false)
	_choque(casa.position + Vector3(0, 3.0, -fondo / 2), Vector3(ancho, 6.0, fondo), true)

func _cara(st: SurfaceTool, q: Array, u: float) -> void:
	var n: Vector3 = (q[1] - q[0]).cross(q[3] - q[0]).normalized()
	var uv := [Vector2(0, 1), Vector2(u, 1), Vector2(u, 0), Vector2(0, 0)]
	for i in [0, 2, 1, 0, 3, 2]:
		st.set_normal(n)
		st.set_uv(uv[i])
		st.add_vertex(q[i])

## Puerta y ventanas: pegadas a la pared y también con filtro suave.
func _calco(padre: Node3D, nombre: String, pos: Vector3, al_suelo: bool) -> void:
	var s := Sprite3D.new()
	s.texture = load("res://arte/texturas/%s.png" % nombre)
	s.pixel_size = 1.0 / 16.0
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = true
	s.centered = not al_suelo
	if al_suelo:
		s.offset = Vector2(-s.texture.get_width() / 2.0, 0)
	s.position = pos
	padre.add_child(s)

## ---------- La casa de Elián (parte 1 de "El inicio") ----------

## Caja de color simple: sirve para muebles y suelos del laboratorio.
func _caja(centro: Vector3, tam: Vector3, color: Color, padre: Node3D, sin_sombra := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = tam
	m.mesh = caja
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	m.material_override = mat
	m.position = centro
	if sin_sombra:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(m)
	return m

## Pared con textura que se repite.
func _pared(centro: Vector3, tam: Vector3, ruta: String, padre: Node3D, repeticiones: Vector2) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = tam
	m.mesh = caja
	var mat := _mat(ruta, true)
	mat.uv1_scale = Vector3(repeticiones.x, repeticiones.y, repeticiones.x)
	m.material_override = mat
	m.position = centro
	padre.add_child(m)
	return m

func _casa_choque(local_centro: Vector3, tam: Vector3) -> void:
	_choque(CASA + local_centro, tam)

## ¿Está este punto (en coordenadas locales) dentro de la casa?
func _en_casa(l: Vector3) -> bool:
	return l.x >= CASA_X0 and l.x <= CASA_X1 and l.z >= CASA_Z0 and l.z <= CASA_Z1

## Altura del suelo de la casa: 0 en la cocina, 1.2 en el cuarto y los 5 escalones en medio.
func _altura_suelo(pos: Vector3) -> float:
	var l := pos - CASA
	if not _en_casa(l):
		return 0.0
	if l.x >= ESCALERA_X0 and l.x <= ESCALERA_X1 and l.z >= ESCALERA_Z0 and l.z < ESCALERA_Z1:
		var alto_paso := (ESCALERA_Z1 - ESCALERA_Z0) / float(ESCALERA_ESCALONES)
		var paso := clampi(int((l.z - ESCALERA_Z0) / alto_paso), 0, ESCALERA_ESCALONES - 1)
		return LOFT_ALTURA - 0.2 * float(paso + 1)
	if l.z <= LOFT_Z:
		return LOFT_ALTURA
	return 0.0

func _casa_interior() -> void:
	var casa := Node3D.new()
	casa.name = "CasaElian"
	casa.position = CASA
	add_child(casa)

	# Suelos: cocina abajo (z >= 0.5) y cuarto arriba (z <= 0.5).
	_caja(Vector3(0, -0.1, 3.75), Vector3(16.0, 0.2, 6.5), Color("#8a6b4a"), casa)
	_caja(Vector3(0, 0.525, -3.25), Vector3(16.0, 1.05, 7.5), Color("#5f4530"), casa)
	_caja(Vector3(0, LOFT_ALTURA - 0.075, -3.25), Vector3(16.0, 0.15, 7.5), Color("#a8763f"), casa)

	# Paredes del norte, oeste, este y sur: todas suben hasta el techo (la sur tiene el hueco de la puerta).
	_pared(Vector3(0, 2.3, -7.0), Vector3(16.3, 4.6, 0.3), "res://arte/texturas/muro_blanco.png", casa, Vector2(8.0, 2.3))
	_pared(Vector3(-8.0, 2.3, 0.0), Vector3(0.3, 4.6, 14.3), "res://arte/texturas/muro_blanco.png", casa, Vector2(7.0, 2.3))
	_pared(Vector3(8.0, 2.3, 0.0), Vector3(0.3, 4.6, 14.3), "res://arte/texturas/muro_blanco.png", casa, Vector2(7.0, 2.3))
	_pared(Vector3(-5.45, 2.3, 7.0), Vector3(5.4, 4.6, 0.3), "res://arte/texturas/muro_blanco.png", casa, Vector2(2.7, 2.3))
	_pared(Vector3(3.45, 2.3, 7.0), Vector3(9.4, 4.6, 0.3), "res://arte/texturas/muro_blanco.png", casa, Vector2(4.7, 2.3))
	_casa_choque(Vector3(0, 2.0, -7.0), Vector3(16.3, 4.0, 0.4))
	_casa_choque(Vector3(-8.0, 2.0, 0.0), Vector3(0.4, 4.0, 14.3))
	_casa_choque(Vector3(8.0, 2.0, 0.0), Vector3(0.4, 4.0, 14.3))
	_casa_choque(Vector3(-5.45, 1.4, 7.0), Vector3(5.4, 2.8, 0.4))
	_casa_choque(Vector3(3.45, 1.4, 7.0), Vector3(9.4, 2.8, 0.4))
	# Solo las paredes altas y el techo frenan la camara (dentro de casa la camara es cenital fija).
	_bloquea_camara(CASA + Vector3(0, 2.3, -7.0), Vector3(16.3, 4.6, 0.4))
	_bloquea_camara(CASA + Vector3(-8.0, 2.3, 0.0), Vector3(0.4, 4.6, 14.3))
	_bloquea_camara(CASA + Vector3(8.0, 2.3, 0.0), Vector3(0.4, 4.6, 14.3))

	# Techo de madera con vigas (solo se ve desde fuera; en la vista cenital se oculta).
	techos_casa.append(_pared(Vector3(0, 4.6, 0.0), Vector3(16.3, 0.2, 14.3), "res://arte/texturas/techo_madera.png", casa, Vector2(8.0, 7.0)))
	for z in [-4.6, -1.6, 1.6, 4.6]:
		techos_casa.append(_caja(Vector3(0, 4.44, z), Vector3(16.0, 0.16, 0.24), Color("#4a2e1a"), casa, true))
	_bloquea_camara(CASA + Vector3(0, 4.6, 0.0), Vector3(16.3, 0.2, 14.3))
	# Dos luces calidas para que el techo no deje la casa a oscuras.
	var luz_techo := OmniLight3D.new()
	luz_techo.light_color = Color("#ffd7a0")
	luz_techo.light_energy = 0.8
	luz_techo.omni_range = 9.0
	luz_techo.position = CASA + Vector3(0, 3.9, 3.6)
	add_child(luz_techo)
	var luz_cuarto := OmniLight3D.new()
	luz_cuarto.light_color = Color("#ffd7a0")
	luz_cuarto.light_energy = 0.7
	luz_cuarto.omni_range = 9.0
	luz_cuarto.position = CASA + Vector3(-1.5, 3.9, -3.0)
	add_child(luz_cuarto)

	# Puerta: marco, felpudo y colisión (cerrada hasta que toque salir).
	_caja(Vector3(-2.82, 1.05, 7.0), Vector3(0.16, 2.1, 0.36), Color("#4a2e1a"), casa)
	_caja(Vector3(-1.18, 1.05, 7.0), Vector3(0.16, 2.1, 0.36), Color("#4a2e1a"), casa)
	_caja(Vector3(-2.0, 2.16, 7.0), Vector3(1.8, 0.16, 0.36), Color("#4a2e1a"), casa)
	_caja(Vector3(-2.0, 0.012, 6.45), Vector3(1.5, 0.024, 0.85), Color("#8c3b2e"), casa, true)
	_casa_choque(Vector3(-2.0, 1.2, 7.0), Vector3(1.6, 2.4, 0.4))

	# Barandal del borde del cuarto (menos el hueco de la escalera).
	_casa_choque(Vector3(-1.6, 1.1, 0.5), Vector3(12.8, 2.2, 0.25))
	for x in [-7.8, -6.2, -4.6, -3.0, -1.4, 0.2, 1.8, 3.4, 4.7]:
		_caja(Vector3(x, 1.2 + 0.45, 0.5), Vector3(0.12, 0.9, 0.14), Color("#4a2e1a"), casa)
	_caja(Vector3(-1.55, 1.2 + 0.86, 0.5), Vector3(12.7, 0.12, 0.2), Color("#5c3a21"), casa)

	# Escalera de 5 escalones (de x = 4.8 hasta la pared del este).
	for i in ESCALERA_ESCALONES:
		var alto := 1.0 - 0.2 * float(i)
		var z := ESCALERA_Z0 + 0.7 * float(i) + 0.35
		_caja(Vector3(6.4, alto / 2.0, z), Vector3(3.2, alto, 0.7), Color("#9b6a3a"), casa)
		_caja(Vector3(ESCALERA_X0 + 0.06, alto + 0.45, z), Vector3(0.12, 0.9, 0.12), Color("#4a2e1a"), casa)
	var largo_rail := sqrt(pow(ESCALERA_Z1 - ESCALERA_Z0 + 0.2, 2.0) + pow(1.06, 2.0))
	var rail := _caja(Vector3(ESCALERA_X0 + 0.06, 1.5, (ESCALERA_Z0 + ESCALERA_Z1) / 2.0), Vector3(0.12, 0.12, largo_rail), Color("#5c3a21"), casa)
	rail.rotation.x = atan2(1.06, ESCALERA_Z1 - ESCALERA_Z0)
	_casa_choque(Vector3(ESCALERA_X0, 1.1, (ESCALERA_Z0 + ESCALERA_Z1) / 2.0), Vector3(0.14, 2.2, ESCALERA_Z1 - ESCALERA_Z0))

	# --- Cuarto de Elián (arriba) ---
	# Cama contra la pared del oeste.
	_caja(Vector3(-6.85, 1.2 + 0.22, -5.6), Vector3(1.7, 0.44, 2.4), Color("#6b4a33"), casa)
	_caja(Vector3(-6.85, 1.2 + 0.5, -5.6), Vector3(1.6, 0.12, 2.3), Color("#efe6d2"), casa)
	_caja(Vector3(-6.85, 1.2 + 0.63, -6.45), Vector3(1.0, 0.14, 0.5), Color("#fffaf0"), casa)
	_caja(Vector3(-6.85, 1.2 + 0.585, -5.0), Vector3(1.62, 0.08, 1.35), Color("#4a6fa5"), casa)
	_casa_choque(Vector3(-6.85, 1.2 + 0.5, -5.6), Vector3(1.8, 1.0, 2.5))

	# Mesita de noche con una vela.
	_caja(Vector3(-5.25, 1.2 + 0.3, -6.5), Vector3(0.7, 0.6, 0.6), Color("#6b4a33"), casa)
	_caja(Vector3(-5.25, 1.2 + 0.68, -6.5), Vector3(0.09, 0.16, 0.09), Color("#f1e7cf"), casa)
	_casa_choque(Vector3(-5.25, 1.2 + 0.35, -6.55), Vector3(0.75, 0.7, 0.65))

	# Armario contra la pared del norte (aquí se cambia de ropa).
	_caja(Vector3(-0.6, 1.2 + 1.1, -6.5), Vector3(2.4, 2.2, 0.7), Color("#5c3a21"), casa)
	_caja(Vector3(-1.22, 1.2 + 1.05, -6.13), Vector3(1.05, 1.85, 0.06), Color("#7a5230"), casa)
	_caja(Vector3(0.02, 1.2 + 1.05, -6.13), Vector3(1.05, 1.85, 0.06), Color("#7a5230"), casa)
	_caja(Vector3(-0.72, 1.2 + 1.0, -6.08), Vector3(0.07, 0.07, 0.05), Color("#e8c97a"), casa)
	_caja(Vector3(-0.48, 1.2 + 1.0, -6.08), Vector3(0.07, 0.07, 0.05), Color("#e8c97a"), casa)
	_casa_choque(Vector3(-0.6, 1.2 + 1.1, -6.5), Vector3(2.5, 2.2, 0.8))

	# Ventana y alfombra.
	_calco(casa, "ventana", Vector3(3.4, 1.2 + 1.5, -6.82), false)
	_caja(Vector3(-2.2, LOFT_ALTURA + 0.012, -3.0), Vector3(3.6, 0.024, 2.4), Color("#7a3b3b"), casa, true)

	# --- Cocina (abajo) ---
	# Lumbre con su luz y su fuego.
	_pared(Vector3(-7.1, 0.6, 3.3), Vector3(1.5, 1.2, 2.0), "res://arte/texturas/muro_ladrillo.png", casa, Vector2(1.0, 0.8))
	_pared(Vector3(-7.55, 2.4, 3.3), Vector3(0.9, 2.4, 1.4), "res://arte/texturas/muro_ladrillo.png", casa, Vector2(0.8, 1.4))
	_caja(Vector3(-6.32, 0.5, 3.3), Vector3(0.08, 0.75, 1.0), Color("#1a1210"), casa, true)
	_casa_choque(Vector3(-7.1, 0.8, 3.3), Vector3(1.5, 1.6, 2.0))
	luz_lumbre = OmniLight3D.new()
	luz_lumbre.light_color = Color("#ff8a3c")
	luz_lumbre.omni_range = 7.0
	luz_lumbre.light_energy = 1.6
	luz_lumbre.position = CASA + Vector3(-5.9, 1.1, 3.3)
	add_child(luz_lumbre)
	var fuego := AnimatedSprite3D.new()
	fuego.sprite_frames = Comun.frames_simple("fuego")
	fuego.pixel_size = 1.0 / 32.0
	fuego.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	fuego.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	fuego.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	fuego.shaded = false
	fuego.position = CASA + Vector3(-6.05, 0.95, 3.3)
	add_child(fuego)
	fuego.play()

	# Madre junto a la lumbre y padre sentado a la mesa.
	var madre := _persona("aldeana")
	madre.position = CASA + Vector3(MADRE_LOCAL.x, 0, MADRE_LOCAL.y)
	add_child(madre)
	_casa_choque(Vector3(MADRE_LOCAL.x, 0.8, MADRE_LOCAL.y), Vector3(0.8, 1.6, 0.6))
	var padre := _persona("aldeano")
	padre.position = CASA + Vector3(PADRE_LOCAL.x, -0.35, PADRE_LOCAL.y)
	add_child(padre)
	_casa_choque(Vector3(PADRE_LOCAL.x, 0.5, PADRE_LOCAL.y), Vector3(0.9, 1.0, 0.7))

	# Mesa, banco y periódico.
	_caja(Vector3(-1.0, 0.75, 4.05), Vector3(2.0, 0.1, 1.15), Color("#8a5a34"), casa)
	for x in [-1.9, -0.1]:
		for z in [3.55, 4.55]:
			_caja(Vector3(x, 0.37, z), Vector3(0.12, 0.74, 0.12), Color("#6b4526"), casa)
	_casa_choque(Vector3(-1.0, 0.5, 4.05), Vector3(2.0, 1.0, 1.15))
	_caja(Vector3(-1.0, 0.45, 4.85), Vector3(1.6, 0.08, 0.36), Color("#8a5a34"), casa)
	_caja(Vector3(-1.7, 0.22, 4.85), Vector3(0.1, 0.44, 0.3), Color("#6b4526"), casa)
	_caja(Vector3(-0.3, 0.22, 4.85), Vector3(0.1, 0.44, 0.3), Color("#6b4526"), casa)
	_casa_choque(Vector3(-1.0, 0.3, 4.85), Vector3(1.6, 0.6, 0.4))
	_caja(Vector3(-1.0, 0.81, 3.8), Vector3(0.6, 0.02, 0.42), Color("#ece4cf"), casa, true)
	_caja(Vector3(-1.0, 0.25, 3.05), Vector3(0.6, 0.08, 0.6), Color("#6b4526"), casa)
	_caja(Vector3(-1.0, 0.75, 2.73), Vector3(0.6, 0.6, 0.08), Color("#6b4526"), casa)

	# Estante con tarros de colores.
	_caja(Vector3(7.6, 0.9, 5.4), Vector3(0.5, 1.8, 2.0), Color("#5c3a21"), casa)
	_casa_choque(Vector3(7.6, 0.9, 5.4), Vector3(0.6, 1.8, 2.0))
	var colores_tarros := [Color("#5f8f4a"), Color("#a84a3a"), Color("#d9b64a"), Color("#4a6fa5"), Color("#8a5a9a"), Color("#c07a3a")]
	var k := 0
	for y in [0.45, 1.0, 1.55]:
		for z in [4.75, 5.35, 5.95]:
			_caja(Vector3(7.31, y, z), Vector3(0.14, 0.26, 0.24), colores_tarros[k % colores_tarros.size()], casa, true)
			k += 1

## ---------- La casa de Elian en Robledal (por fuera) ----------

## Casa de Elian vista desde la calle: paredes blancas, techo de madera, chimenea con humo,
## dos ventanas con flores, farol junto a la puerta y camino de piedras. La puerta da al sur.
func _casa_elian_pueblo() -> void:
	var ancho := CASA_PUEBLO_ANCHO
	var fondo := CASA_PUEBLO_FONDO
	var alto := 3.4
	var pico := 2.2
	var casa := Node3D.new()
	casa.name = "CasaElianPueblo"
	casa.position = CASA_PUEBLO
	add_child(casa)
	var mat_muro := _mat("res://arte/texturas/muro_blanco.png", true)
	var mat_techo := _mat("res://arte/texturas/techo_madera.png", true)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x0 := -ancho / 2.0
	var x1 := ancho / 2.0
	var z0 := -fondo
	var z1 := 0.0
	_cara(st, [Vector3(x0, 0, z1), Vector3(x1, 0, z1), Vector3(x1, alto, z1), Vector3(x0, alto, z1)], ancho / 6.0)
	_cara(st, [Vector3(x1, 0, z0), Vector3(x0, 0, z0), Vector3(x0, alto, z0), Vector3(x1, alto, z0)], ancho / 6.0)
	_cara(st, [Vector3(x0, 0, z0), Vector3(x0, 0, z1), Vector3(x0, alto, z1), Vector3(x0, alto, z0)], fondo / 6.0)
	_cara(st, [Vector3(x1, 0, z1), Vector3(x1, 0, z0), Vector3(x1, alto, z0), Vector3(x1, alto, z1)], fondo / 6.0)
	for z in [z1, z0]:
		var a := Vector3(x0, alto, z)
		var b := Vector3(x1, alto, z)
		var p := Vector3(0, alto + pico, z)
		if z == z0:
			var tmp := a
			a = b
			b = tmp
		for v in [[a, Vector2(0, 0.25)], [p, Vector2(ancho / 12.0, 0.05)], [b, Vector2(ancho / 6.0, 0.25)]]:
			st.set_uv(v[1])
			st.add_vertex(v[0])
	st.generate_normals()
	var muros := st.commit()
	var techo := SurfaceTool.new()
	techo.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vuelo := 0.45
	var cima_a := Vector3(0, alto + pico, z1 + vuelo)
	var cima_b := Vector3(0, alto + pico, z0 - vuelo)
	for lado in [-1.0, 1.0]:
		var alero_a := Vector3(lado * (x1 + vuelo), alto - 0.25, z1 + vuelo)
		var alero_b := Vector3(lado * (x1 + vuelo), alto - 0.25, z0 - vuelo)
		var largo := cima_a.distance_to(alero_a) / 2.0
		var hondo := (fondo + vuelo * 2) / 2.0
		var q := [cima_a, alero_a, alero_b, cima_b] if lado > 0 else [alero_a, cima_a, cima_b, alero_b]
		var uv := [Vector2(0, 0), Vector2(largo, 0), Vector2(largo, hondo), Vector2(0, hondo)] if lado > 0 else [Vector2(largo, 0), Vector2(0, 0), Vector2(0, hondo), Vector2(largo, hondo)]
		for i in [0, 2, 1, 0, 3, 2]:
			techo.set_uv(uv[i])
			techo.add_vertex(q[i])
	techo.generate_normals()
	techo.commit(muros)
	muros.surface_set_material(0, mat_muro)
	muros.surface_set_material(1, mat_techo)
	var malla := MeshInstance3D.new()
	malla.mesh = muros
	casa.add_child(malla)

	# Cimientos, puerta con marco, pomo y escalon de piedra.
	_caja(Vector3(0, 0.07, -fondo / 2.0 - 0.06), Vector3(ancho + 0.3, 0.16, fondo + 0.16), Color("#8b857a"), casa)
	_calco(casa, "puerta", Vector3(0, 0.03, 0.04), true)
	_caja(Vector3(-0.8, 1.1, 0.08), Vector3(0.16, 2.2, 0.2), Color("#4a2e1a"), casa)
	_caja(Vector3(0.8, 1.1, 0.08), Vector3(0.16, 2.2, 0.2), Color("#4a2e1a"), casa)
	_caja(Vector3(0, 2.26, 0.08), Vector3(1.76, 0.16, 0.2), Color("#4a2e1a"), casa)
	_caja(Vector3(0.5, 1.05, 0.07), Vector3(0.08, 0.08, 0.08), Color("#d8b24a"), casa)
	_caja(Vector3(0, 0.075, 0.42), Vector3(1.9, 0.15, 0.75), Color("#a39b8d"), casa)

	# Dos ventanas (1,5 x 1,56 m) con marco, alfeizar, jardinera y flores de colores.
	for wx in [-2.35, 2.35]:
		_calco(casa, "ventana", Vector3(wx, 1.6, 0.04), false)
		_caja(Vector3(wx, 2.441, 0.08), Vector3(1.78, 0.12, 0.18), Color("#4a2e1a"), casa)
		for lado in [-0.82, 0.82]:
			_caja(Vector3(wx + lado, 1.6, 0.08), Vector3(0.14, 1.56, 0.18), Color("#4a2e1a"), casa)
		_caja(Vector3(wx, 0.759, 0.1), Vector3(1.78, 0.12, 0.26), Color("#5c3a21"), casa)
		_caja(Vector3(wx, 0.61, 0.18), Vector3(1.3, 0.24, 0.26), Color("#6b4526"), casa)
		var flores := [Color("#d84a4a"), Color("#f0c84a"), Color("#b46ad8"), Color("#f2efe4")]
		for i in 4:
			_caja(Vector3(wx - 0.42 + 0.28 * i, 0.79, 0.2), Vector3(0.18, 0.22, 0.18), flores[i], casa)

	# Farol encendido junto a la puerta.
	_caja(Vector3(-1.25, 2.3, 0.1), Vector3(0.07, 0.07, 0.22), Color("#2b2b2b"), casa)
	_caja(Vector3(-1.25, 2.08, 0.2), Vector3(0.22, 0.3, 0.18), Color("#2b2b2b"), casa)
	_caja(Vector3(-1.25, 2.08, 0.3), Vector3(0.14, 0.2, 0.03), Color("#ffd98a"), casa, true)
	var farol := OmniLight3D.new()
	farol.light_color = Color("#ffcf8a")
	farol.light_energy = 0.7
	farol.omni_range = 4.0
	farol.position = Vector3(-1.25, 2.0, 0.6)
	casa.add_child(farol)

	# Chimenea de ladrillo con su humo y caballete de madera en la cumbrera.
	_caja(Vector3(0, alto + pico + 0.04, -fondo / 2.0), Vector3(0.26, 0.16, fondo + 0.95), Color("#4a2e1a"), casa)
	_pared(Vector3(2.3, 5.2, -3.4), Vector3(0.8, 3.6, 0.8), "res://arte/texturas/muro_ladrillo.png", casa, Vector2(0.5, 2.4))
	_caja(Vector3(2.3, 7.02, -3.4), Vector3(0.95, 0.14, 0.95), Color("#4a2e1a"), casa)
	humo_chimenea.clear()
	for i in 3:
		var humo := MeshInstance3D.new()
		var esfera := SphereMesh.new()
		esfera.radius = 0.32
		esfera.height = 0.64
		esfera.radial_segments = 8
		esfera.rings = 4
		humo.mesh = esfera
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#e8e4dc")
		mat.roughness = 1.0
		humo.material_override = mat
		humo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		humo.position = Vector3(2.3, 7.15, -3.4)
		casa.add_child(humo)
		humo_chimenea.append(humo)

	# Camino de piedras desde la puerta hacia la plaza.
	var piedras := [Vector3(0.0, 0.015, 0.75), Vector3(0.35, 0.015, 1.45), Vector3(0.95, 0.015, 2.0), Vector3(1.75, 0.015, 2.35), Vector3(2.6, 0.015, 2.5)]
	for piedra in piedras:
		_caja(piedra, Vector3(0.95, 0.03, 0.6), Color("#9c9488"), casa, true)

	# Arbustos verdes a los lados del escalon.
	for bx in [-3.1, 3.1]:
		for j in 3:
			var arbusto := MeshInstance3D.new()
			var esfera2 := SphereMesh.new()
			esfera2.radius = 0.34
			esfera2.height = 0.5
			arbusto.mesh = esfera2
			var mat2 := StandardMaterial3D.new()
			mat2.albedo_color = Color("#3f6b35") if j != 1 else Color("#4d7f3e")
			mat2.roughness = 1.0
			arbusto.material_override = mat2
			arbusto.position = Vector3(bx + (j - 1) * 0.3, 0.3, 0.95 + absf(j - 1) * 0.18)
			arbusto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			casa.add_child(arbusto)

	# Toda la casa es solida y tambien frena la camara.
	_choque(CASA_PUEBLO + Vector3(0, 3.0, -fondo / 2.0), Vector3(ancho, 6.0, fondo), true)

## El humo de la chimenea sube despacio y se va desvaneciendo.
func _animar_humo() -> void:
	var n := humo_chimenea.size()
	for i in n:
		var humo: MeshInstance3D = humo_chimenea[i]
		var p := fmod(t * 0.16 + float(i) / float(n), 1.0)
		humo.position = Vector3(2.3 + sin(t * 0.8 + float(i) * 1.9) * 0.22 * p, 7.15 + p * 2.4, -3.4 + cos(t * 0.6 + float(i)) * 0.15 * p)
		var esc := lerpf(0.35, 1.0, p)
		humo.scale = Vector3(esc, esc, esc)
		humo.transparency = p * 0.85

## ---------- La tienda de Vellambre: edificio e interior (parte 2) ----------

## Fachada distinta a las casas: paredes de troncos, toldo de rayas rojas y crema,
## cartel con un frasco dibujado y tarros de colores en la ventana. Mira al sur, hacia la plaza.
func _tienda_edificio() -> void:
	var ancho := TIENDA_ANCHO
	var fondo := TIENDA_FONDO
	var alto := 3.5
	var pico := 2.4
	var mat_muro := _mat("res://arte/texturas/muro_troncos.png", true)
	var mat_techo := _mat("res://arte/texturas/techo_madera.png", true)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var x0 := -ancho / 2.0
	var x1 := ancho / 2.0
	var z0 := -fondo
	var z1 := 0.0
	_cara(st, [Vector3(x0, 0, z1), Vector3(x1, 0, z1), Vector3(x1, alto, z1), Vector3(x0, alto, z1)], ancho / 6.0)
	_cara(st, [Vector3(x1, 0, z0), Vector3(x0, 0, z0), Vector3(x0, alto, z0), Vector3(x1, alto, z0)], ancho / 6.0)
	_cara(st, [Vector3(x0, 0, z0), Vector3(x0, 0, z1), Vector3(x0, alto, z1), Vector3(x0, alto, z0)], fondo / 6.0)
	_cara(st, [Vector3(x1, 0, z1), Vector3(x1, 0, z0), Vector3(x1, alto, z0), Vector3(x1, alto, z1)], fondo / 6.0)
	for z in [z1, z0]:
		var a := Vector3(x0, alto, z)
		var b := Vector3(x1, alto, z)
		var p := Vector3(0, alto + pico, z)
		if z == z0:
			var tmp := a
			a = b
			b = tmp
		for v in [[a, Vector2(0, 0.25)], [p, Vector2(ancho / 12.0, 0.05)], [b, Vector2(ancho / 6.0, 0.25)]]:
			st.set_uv(v[1])
			st.add_vertex(v[0])
	st.generate_normals()
	var muros := st.commit()
	var techo := SurfaceTool.new()
	techo.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vuelo := 0.45
	var cima_a := Vector3(0, alto + pico, z1 + vuelo)
	var cima_b := Vector3(0, alto + pico, z0 - vuelo)
	for lado in [-1.0, 1.0]:
		var alero_a := Vector3(lado * (x1 + vuelo), alto - 0.25, z1 + vuelo)
		var alero_b := Vector3(lado * (x1 + vuelo), alto - 0.25, z0 - vuelo)
		var largo := cima_a.distance_to(alero_a) / 2.0
		var hondo := (fondo + vuelo * 2) / 2.0
		var q := [cima_a, alero_a, alero_b, cima_b] if lado > 0 else [alero_a, cima_a, cima_b, alero_b]
		var uv := [Vector2(0, 0), Vector2(largo, 0), Vector2(largo, hondo), Vector2(0, hondo)] if lado > 0 else [Vector2(largo, 0), Vector2(0, 0), Vector2(0, hondo), Vector2(largo, hondo)]
		for i in [0, 2, 1, 0, 3, 2]:
			techo.set_uv(uv[i])
			techo.add_vertex(q[i])
	techo.generate_normals()
	techo.commit(muros)
	muros.surface_set_material(0, mat_muro)
	muros.surface_set_material(1, mat_techo)
	var casa := MeshInstance3D.new()
	casa.mesh = muros
	casa.position = TIENDA_POS
	add_child(casa)

	# Puerta con marco y felpudo; ventana a la derecha con tarros de colores.
	_calco(casa, "puerta", Vector3(0, 0, 0.03), true)
	_calco(casa, "ventana", Vector3(2.4, 1.8, 0.03), false)
	_caja(Vector3(-1.08, 1.05, 0.07), Vector3(0.14, 2.1, 0.18), Color("#4a2e1a"), casa)
	_caja(Vector3(1.08, 1.05, 0.07), Vector3(0.14, 2.1, 0.18), Color("#4a2e1a"), casa)
	_caja(Vector3(0, 2.13, 0.07), Vector3(2.3, 0.14, 0.18), Color("#4a2e1a"), casa)
	_caja(Vector3(0, 0.012, 0.55), Vector3(1.4, 0.024, 0.8), Color("#8c3b2e"), casa, true)
	_caja(Vector3(2.4, 0.78, 0.15), Vector3(2.15, 0.08, 0.28), Color("#5c3a21"), casa, true)
	var colores_tarros := [Color("#c0392b"), Color("#2e7d4f"), Color("#d9a02b"), Color("#3b6ea5"), Color("#8a4f9e")]
	for i in 5:
		_caja(Vector3(1.56 + 0.42 * i, 1.0, 0.14), Vector3(0.27, 0.4, 0.14), colores_tarros[i], casa, true)
		_caja(Vector3(1.56 + 0.42 * i, 1.22, 0.14), Vector3(0.29, 0.06, 0.16), Color("#4a2e1a"), casa, true)

	# Cartel con un frasco dibujado, en lo alto del frente.
	var cartel := Sprite3D.new()
	cartel.texture = load("res://arte/tienda/cartel_frasco.png")
	cartel.pixel_size = 1.0 / 16.0
	cartel.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	cartel.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	cartel.shaded = false
	cartel.position = Vector3(0, 3.95, 0.08)
	casa.add_child(cartel)

	# Toldo de rayas rojas y crema, inclinado sobre la puerta y la ventana.
	var toldo := Node3D.new()
	toldo.position = Vector3(0, 2.45, 0.5)
	toldo.rotation.x = 0.36
	casa.add_child(toldo)
	for i in 8:
		var color_raya := Color("#b8433a") if i % 2 == 0 else Color("#f2e2bd")
		_caja(Vector3(-3.675 + 1.05 * i, 0.0, 0.0), Vector3(1.05, 0.07, 1.5), color_raya, toldo)
	for i in 8:
		var color_ribete := Color("#9c352d") if i % 2 == 0 else Color("#dccba6")
		_caja(Vector3(-3.675 + 1.05 * i, -0.13, 0.72), Vector3(1.05, 0.22, 0.06), color_ribete, toldo)

	_choque(casa.position + Vector3(0, 3.0, -fondo / 2), Vector3(ancho, 6.0, fondo), true)

## Interior de la tienda: mostrador al fondo, estantes de madera con tarros y telas colgadas.
func _tienda_interior() -> void:
	var t := Node3D.new()
	t.name = "TiendaVellambre"
	t.position = TIENDA_INT
	add_child(t)

	# Suelo, paredes (todas altas; la sur con hueco para la puerta) y choques.
	_caja(Vector3(0, -0.1, 0), Vector3(10.2, 0.2, 8.2), Color("#8a6b4a"), t)
	_pared(Vector3(0, 1.6, -4.0), Vector3(10.3, 3.2, 0.3), "res://arte/texturas/muro_troncos.png", t, Vector2(5.0, 1.6))
	_pared(Vector3(-5.0, 1.6, 0.0), Vector3(0.3, 3.2, 8.3), "res://arte/texturas/muro_troncos.png", t, Vector2(4.0, 1.6))
	_pared(Vector3(5.0, 1.6, 0.0), Vector3(0.3, 3.2, 8.3), "res://arte/texturas/muro_troncos.png", t, Vector2(4.0, 1.6))
	_pared(Vector3(-2.875, 1.6, 4.0), Vector3(4.25, 3.2, 0.3), "res://arte/texturas/muro_troncos.png", t, Vector2(2.1, 1.6))
	_pared(Vector3(2.875, 1.6, 4.0), Vector3(4.25, 3.2, 0.3), "res://arte/texturas/muro_troncos.png", t, Vector2(2.1, 1.6))
	_choque(TIENDA_INT + Vector3(0, 1.6, -4.0), Vector3(10.3, 3.6, 0.4), true)
	_choque(TIENDA_INT + Vector3(-5.0, 1.6, 0.0), Vector3(0.4, 3.6, 8.3), true)
	_choque(TIENDA_INT + Vector3(5.0, 1.6, 0.0), Vector3(0.4, 3.6, 8.3), true)
	_choque(TIENDA_INT + Vector3(-2.875, 1.4, 4.0), Vector3(4.25, 2.8, 0.4))
	_choque(TIENDA_INT + Vector3(2.875, 1.4, 4.0), Vector3(4.25, 2.8, 0.4))

	# Techo de madera con vigas (solo se ve desde fuera; en la vista cenital se oculta).
	techos_tienda.append(_pared(Vector3(0, 3.2, 0.0), Vector3(10.3, 0.2, 8.3), "res://arte/texturas/techo_madera.png", t, Vector2(5.0, 4.0)))
	for z in [-2.7, 0.0, 2.7]:
		techos_tienda.append(_caja(Vector3(0, 3.06, z), Vector3(10.0, 0.14, 0.22), Color("#4a2e1a"), t, true))
	_bloquea_camara(TIENDA_INT + Vector3(0, 3.2, 0.0), Vector3(10.3, 0.2, 8.3))

	# Marco de la puerta de salida y felpudo.
	_caja(Vector3(-0.83, 1.05, 4.0), Vector3(0.16, 2.1, 0.36), Color("#4a2e1a"), t)
	_caja(Vector3(0.83, 1.05, 4.0), Vector3(0.16, 2.1, 0.36), Color("#4a2e1a"), t)
	_caja(Vector3(0.0, 2.16, 4.0), Vector3(1.8, 0.16, 0.36), Color("#4a2e1a"), t)
	_caja(Vector3(0.0, 0.012, 3.45), Vector3(1.4, 0.024, 0.8), Color("#8c3b2e"), t, true)
	_choque(TIENDA_INT + Vector3(0.0, 1.2, 4.0), Vector3(1.5, 2.4, 0.4))

	# Mostrador al fondo.
	_caja(Vector3(0, 0.5, -1.6), Vector3(5.0, 1.0, 0.8), Color("#6b4526"), t)
	_caja(Vector3(0, 1.05, -1.6), Vector3(5.2, 0.1, 0.95), Color("#9b6a3a"), t)
	_caja(Vector3(0, 0.5, -1.17), Vector3(4.6, 0.72, 0.06), Color("#7f5630"), t)
	_choque(TIENDA_INT + Vector3(0, 0.6, -1.6), Vector3(5.0, 1.2, 0.9))
	# Frasco de franger y otros tarros sobre el mostrador.
	_caja(Vector3(1.0, 1.24, -1.45), Vector3(0.3, 0.36, 0.3), Color("#8fae3c"), t)
	_caja(Vector3(1.0, 1.45, -1.45), Vector3(0.34, 0.08, 0.34), Color("#4a2e1a"), t)
	_caja(Vector3(1.55, 1.22, -1.5), Vector3(0.24, 0.3, 0.24), Color("#d9a02b"), t)
	_caja(Vector3(-1.5, 1.2, -1.5), Vector3(0.26, 0.26, 0.26), Color("#c0392b"), t)
	_caja(Vector3(-2.0, 1.24, -1.45), Vector3(0.22, 0.34, 0.22), Color("#3b6ea5"), t)

	# Estante grande de madera en la pared del fondo, con baldas y tarros de colores.
	_caja(Vector3(0, 1.5, -3.72), Vector3(5.4, 2.8, 0.4), Color("#5c3a21"), t)
	for y in [0.5, 1.1, 1.7, 2.3]:
		_caja(Vector3(0, y, -3.48), Vector3(5.2, 0.08, 0.36), Color("#7a5230"), t)
	var colores := [Color("#5f8f4a"), Color("#a84a3a"), Color("#d9b64a"), Color("#4a6fa5"), Color("#8a5a9a"), Color("#c07a3a")]
	var k := 0
	for y in [0.5, 1.1, 1.7, 2.3]:
		for x in [-2.2, -1.6, -1.0, -0.4, 0.4, 1.0, 1.6, 2.2]:
			var alto_tarro := 0.3 if k % 3 != 0 else 0.4
			_caja(Vector3(x, y + 0.06 + alto_tarro / 2.0, -3.42), Vector3(0.26, alto_tarro, 0.2), colores[k % colores.size()], t, true)
			k += 1
	_caja(Vector3(0, 1.05, -3.52), Vector3(5.4, 0.12, 0.12), Color("#4a2e1a"), t)

	# Estante de la pared derecha (este) con más tarros.
	_caja(Vector3(4.72, 1.3, -1.2), Vector3(0.4, 2.6, 3.2), Color("#5c3a21"), t)
	for y in [0.55, 1.2, 1.85]:
		_caja(Vector3(4.48, y, -1.2), Vector3(0.36, 0.08, 3.0), Color("#7a5230"), t)
		for j in 6:
			var c2: Color = colores[(j + k) % colores.size()]
			_caja(Vector3(4.42, y + 0.2, -2.45 + 0.5 * j), Vector3(0.2, 0.3, 0.26), c2, t, true)
	_choque(TIENDA_INT + Vector3(4.6, 1.3, -1.2), Vector3(0.6, 2.6, 3.2))

	# Telas colgadas en la pared izquierda (oeste), de un palo de madera.
	_caja(Vector3(-4.72, 2.5, 0.6), Vector3(0.1, 0.1, 3.6), Color("#4a2e1a"), t)
	var telas := [Color("#8a3b3b"), Color("#3b5f8a"), Color("#3f7a4a"), Color("#b8862e")]
	for j in 4:
		_caja(Vector3(-4.68, 1.6, -0.75 + 0.9 * j), Vector3(0.08, 1.75, 0.72), telas[j], t, true)
		_caja(Vector3(-4.63, 2.28, -0.75 + 0.9 * j), Vector3(0.06, 0.14, 0.74), Color("#2c1c11"), t, true)

	# Don Isidro, detrás del mostrador.
	var isidro := _persona("tendero")
	isidro.position = TIENDA_INT + Vector3(TIENDA_ISIDRO_LOCAL.x, 0, TIENDA_ISIDRO_LOCAL.y)
	add_child(isidro)
	_choque(isidro.position + Vector3(0, 0.8, 0), Vector3(0.8, 1.6, 0.6))

	# Luz cálida para que la tienda se vea acogedora.
	var luz := OmniLight3D.new()
	luz.light_color = Color("#ffe0b0")
	luz.light_energy = 1.1
	luz.omni_range = 10.0
	luz.position = TIENDA_INT + Vector3(0, 2.7, 0.0)
	add_child(luz)

## Dibujo plano de pixel art que siempre mira a la cámara (árboles, rocas, hoguera, personas).
func _dibujo(s: SpriteBase3D, pos: Vector3, alto_px: float) -> void:
	s.pixel_size = 1.0 / 16.0
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = true
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	s.position = pos + Vector3(0, alto_px / 16.0, 0)
	add_child(s)

func _arbol(pos: Vector3, v: int) -> void:
	var s := Sprite3D.new()
	s.texture = load("res://arte/otros/arboles.png")
	s.region_enabled = true
	s.region_rect = Rect2(ARBOLES[v], Vector2(74, 124))
	_dibujo(s, pos, 124.0 / 2 - 4)
	_choque(pos + Vector3(0, 1, 0), Vector3(0.9, 2, 0.6))

func _roca(pos: Vector3, v: int) -> void:
	var tipos := [Rect2(2, 19, 28, 43), Rect2(35, 19, 26, 27), Rect2(98, 19, 28, 43)]
	var s := Sprite3D.new()
	s.texture = load("res://arte/otros/rocas.png")
	s.region_enabled = true
	s.region_rect = tipos[v]
	_dibujo(s, pos, tipos[v].size.y / 2 - 1)
	_choque(pos + Vector3(0, 0.5, 0), Vector3(1.2, 1, 0.6))

func _hoguera(pos: Vector3) -> void:
	luz_fuego = OmniLight3D.new()
	luz_fuego.light_color = Color("#ff9a3c")
	luz_fuego.omni_range = 8.0
	luz_fuego.light_energy = 2.0
	luz_fuego.position = pos + Vector3(0, 1.2, 0)
	add_child(luz_fuego)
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

## Una persona: dibujo de pixel art que mira a la cámara. El héroe se anima aparte.
func _persona(tipo: String) -> Node3D:
	var s := AnimatedSprite3D.new()
	s.sprite_frames = Comun.frames_heroe() if tipo == "heroe" else Comun.frames_simple(tipo)
	s.pixel_size = 1.0 / 16.0
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.shaded = true
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var alto := 14.0 if tipo in ["heroe", "mago", "caballero", "encapuchado"] else 15.0
	s.position.y = alto / 16.0
	s.name = "Dibujo"
	if tipo != "heroe":
		s.play()
	var caja := Node3D.new()
	caja.add_child(s)
	# Dibujo visto desde arriba para la vista cenital (tumbado en el suelo, como en un mapa).
	if tipo in ["heroe", "aldeana", "aldeano", "tendero"]:
		var c := AnimatedSprite3D.new()
		c.sprite_frames = Comun.frames_heroe_cenital() if tipo == "heroe" else Comun.frames_simple_cenital(tipo)
		c.pixel_size = 1.0 / 16.0
		c.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		c.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		c.shaded = true
		c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		c.rotation.x = -PI / 2.0
		c.position = Vector3(0.0, CENITAL_Y, 0.0)
		c.name = "DibujoCenital"
		c.visible = false
		if tipo != "heroe":
			c.play()
		caja.add_child(c)
		dibujos_cenitales.append([s, c])
	return caja

func _choque(centro: Vector3, tam: Vector3, bloquea_camara := false) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = 3 if bloquea_camara else 1
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = tam
	forma.shape = caja
	cuerpo.position = centro
	cuerpo.add_child(forma)
	add_child(cuerpo)

## Solido invisible que solo frena la camara (no choca con el jugador).
func _bloquea_camara(centro: Vector3, tam: Vector3) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.collision_layer = CAPA_CAMARA
	cuerpo.collision_mask = 0
	var forma := CollisionShape3D.new()
	var caja := BoxShape3D.new()
	caja.size = tam
	forma.shape = caja
	cuerpo.position = centro
	cuerpo.add_child(forma)
	add_child(cuerpo)

func _bordes() -> void:
	_choque(Vector3(datos.ancho / 2.0, 1, -0.5), Vector3(datos.ancho, 2, 1))
	_choque(Vector3(datos.ancho / 2.0, 1, datos.alto + 0.5), Vector3(datos.ancho, 2, 1))
	_choque(Vector3(-0.5, 1, datos.alto / 2.0), Vector3(1, 2, datos.alto))
	_choque(Vector3(datos.ancho + 0.5, 1, datos.alto / 2.0), Vector3(1, 2, datos.alto))

func _heroe() -> void:
	heroe = CharacterBody3D.new()
	heroe.position = Vector3(datos.inicio.x, 0, datos.inicio.y)
	var forma := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.radius = 0.35
	capsula.height = 1.4
	forma.shape = capsula
	forma.position.y = 0.7
	heroe.add_child(forma)
	figura = _persona("heroe")
	dibujo_heroe = figura.get_node("Dibujo")
	dibujo_y_base = dibujo_heroe.position.y
	dibujo_cenital = figura.get_node("DibujoCenital")
	dibujo_cenital_y_base = dibujo_cenital.position.y
	heroe.add_child(figura)
	add_child(heroe)
## ---------- Captura de pantalla (para revisar el resultado) ----------

func _preparar_captura(args: PackedStringArray) -> void:
	var escena := ""
	var ruta := ""
	for arg in args:
		if arg.begins_with("--escena="):
			escena = arg.trim_prefix("--escena=")
		elif arg.begins_with("--captura="):
			ruta = arg.trim_prefix("--captura=")
	if escena == "menu":
		_mostrar_menu_principal()
	elif escena == "controles":
		_abrir_controles("principal")
		_actualizar_botones_controles()
	elif escena == "pausa":
		_modo_pueblo_en_juego()
		_abrir_pausa()
	elif escena == "hablando":
		_modo_pueblo_en_juego()
		heroe.position = Vector3(21, 0, 19.5)
		await get_tree().physics_frame
		await get_tree().physics_frame
		_pulsar_hablar()
	elif escena == "tienda":
		_preparar_tienda_para_captura(30, true)
	elif escena == "parte2_tienda_fuera":
		_modo_pueblo_en_juego()
		luntos = 20
		_actualizar_hud()
		_poner_mision("Ve a la tienda y compra un franger", "Está junto a la plaza: pregunta por el toldo de rayas.")
		heroe.position = Vector3(22.6, 0, 16.4)
		_reiniciar_camara()
		camara_dist_meta = 11.5
		camara_dist = 11.5
		camara_centro = heroe.position + Vector3(0, 1.2, 0)
		_actualizar_camara(0.0)
		await get_tree().process_frame
	elif escena == "parte2_tienda_dentro":
		_preparar_tienda_para_captura(20, false)
	elif escena == "parte2_compra":
		_preparar_tienda_para_captura(20, true)
	elif escena == "parte2_casa_fuera":
		_modo_pueblo_en_juego()
		heroe.position = Vector3(CASA_PUEBLO.x, 0, CASA_PUEBLO.z + 5.2)
		_reiniciar_camara()
		camara_dist_meta = 11.5
		camara_dist = 11.5
		camara_centro = heroe.position + Vector3(0, 1.2, 0)
		_actualizar_camara(0.0)
		await get_tree().process_frame
	elif escena == "parte2_encapuchado":
		_modo_pueblo_en_juego()
		luntos = 5
		_actualizar_hud()
		heroe.position = Vector3(TIENDA_POS.x, 0, TIENDA_POS.z + 1.15)
		_reiniciar_camara()
		_poner_mision("Vuelve a casa con el franger", NOTA_FIN_PARTE_2)
		_iniciar_guion("encapuchado", "")
		await get_tree().process_frame
	elif escena == "girada":
		_modo_pueblo_en_juego()
		heroe.position = Vector3(24, 0, 23)
		camara_yaw_meta = 0.85
		camara_dist_meta = 6.5
		_actualizar_camara(0.0)
	elif escena == "seguir":
		_modo_pueblo_en_juego()
		heroe.position = Vector3(24, 0, 23)
		modo_camara = ModoCama.SEGUIR
		_actualizar_etiqueta_camara()
		camara_yaw_meta = -1.25
		_actualizar_camara(0.0)
	elif escena == "esquive":
		_modo_pueblo_en_juego()
		heroe.position = Vector3(24, 0, 23)
		camara_yaw_meta = 0.0
		camara_yaw = 0.0
		camara_dist_meta = 7.5
		_actualizar_camara(0.0)
		Input.action_press("derecha")
		await get_tree().physics_frame
		await get_tree().physics_frame
		_intentar_esquivar()
		for i in 6:
			await get_tree().physics_frame
	elif escena == "parte1_dormitorio":
		_entrar_parte_1_para_captura()
		await get_tree().process_frame
	elif escena == "parte1_opciones":
		_entrar_parte_1_para_captura()
		for i in 4:
			_pulsar_hablar()
		await get_tree().process_frame
	elif escena == "parte1_cocina":
		_entrar_parte_1_para_captura()
		_saltar_despertar()
		heroe.position = CASA + Vector3(1.5, 0.0, 3.8)
		camara_yaw_meta = 0.0
		camara_yaw = 0.0
		camara_dist_meta = 9.5
		camara_dist = 9.5
		camara_centro = heroe.position + Vector3(0, 1.2, 0)
		_actualizar_camara(0.0)
		_iniciar_guion("cocina", "cambiar")
		_pulsar_hablar()
		await get_tree().process_frame
	elif escena == "parte1_armario":
		_entrar_parte_1_para_captura()
		_saltar_despertar()
		etapa = "cambiar"
		_poner_mision("Ve a tu cuarto y cámbiate")
		heroe.position = CASA + Vector3(ARMARIO_LOCAL.x, LOFT_ALTURA, ARMARIO_LOCAL.y)
		camara_centro = heroe.position + Vector3(0, 1.2, 0)
		_actualizar_camara(0.0)
		await get_tree().process_frame
	elif escena == "parte1_cambiada":
		_entrar_parte_1_para_captura()
		_saltar_despertar()
		pajama = false
		_ropa_heroe("heroe")
		etapa = "salir"
		_poner_mision("Ve a la tienda y compra un franger")
		heroe.position = CASA + Vector3(-0.6, LOFT_ALTURA, -4.6)
		camara_centro = heroe.position + Vector3(0, 1.2, 0)
		_actualizar_camara(0.0)
		await get_tree().process_frame
	elif escena == "parte1_salida" or escena == "parte2_salida_casa":
		_modo_pueblo_en_juego()
		_llegar_al_pueblo()
		await get_tree().process_frame
	elif escena == "parte1_dormitorio_cenital":
		_entrar_parte_1_para_captura()
		await get_tree().process_frame
	elif escena == "parte1_cocina_cenital":
		_entrar_parte_1_para_captura()
		_saltar_despertar()
		heroe.position = CASA + Vector3(1.5, 0.0, 3.8)
		_reiniciar_camara()
		_iniciar_guion("cocina", "cambiar")
		_pulsar_hablar()
		await get_tree().process_frame
	elif escena == "parte1_armario_cenital":
		_entrar_parte_1_para_captura()
		_saltar_despertar()
		etapa = "cambiar"
		_poner_mision("Ve a tu cuarto y cámbiate")
		heroe.position = CASA + Vector3(ARMARIO_LOCAL.x, LOFT_ALTURA, ARMARIO_LOCAL.y)
		_reiniciar_camara()
		await get_tree().process_frame
	elif escena == "parte1_cambiada_cenital":
		_entrar_parte_1_para_captura()
		_saltar_despertar()
		pajama = false
		_ropa_heroe("heroe")
		etapa = "salir"
		_poner_mision("Ve a la tienda y compra un franger")
		heroe.position = CASA + Vector3(-0.6, LOFT_ALTURA, -4.6)
		_reiniciar_camara()
		await get_tree().process_frame
	elif escena == "parte2_tienda_dentro_cenital":
		_preparar_tienda_para_captura(20, false)
		await get_tree().process_frame
	elif escena == "parte2_compra_cenital":
		_preparar_tienda_para_captura(20, true)
		await get_tree().process_frame
	elif escena == "parte2_puerta_casa":
		_modo_pueblo_en_juego()
		heroe.position = CASA_PUEBLO + Vector3(0, 0, 1.5)
		_reiniciar_camara()
		_poner_mision("Ve a la tienda y compra un franger", "Está junto a la plaza: pregunta por el toldo de rayas.")
		_actualizar_aviso()
		await get_tree().process_frame
	elif escena == "parte2_casa_dentro_cenital":
		_modo_pueblo_en_juego()
		luntos = 5
		franger_comprado = true
		encapuchado_visto = true
		mochila["franger"] = 1
		_actualizar_hud()
		heroe.position = CASA + Vector3(PUERTA_LOCAL.x, 0.0, PUERTA_LOCAL.y - 0.9)
		_reiniciar_camara()
		_poner_mision("Vuelve a casa con el franger", NOTA_FIN_PARTE_2)
		_actualizar_aviso()
		await get_tree().process_frame
	else:
		_modo_pueblo_en_juego()
	if ruta != "":
		get_tree().paused = true
		await get_tree().process_frame
		await get_tree().process_frame
		for i in 15:
			await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png(ruta)
		print("CAPTURA: " + ruta)
		get_tree().quit()

## ---------- Pruebas automáticas (--prueba) ----------

func _comprobar(nombre: String, cond: bool, extra: String = "") -> void:
	if cond:
		_ok += 1
		print("PRUEBA OK: %s%s" % [nombre, (" (" + extra + ")") if extra != "" else ""])
	else:
		_fallos += 1
		print("PRUEBA FALLO: %s%s" % [nombre, (" (" + extra + ")") if extra != "" else ""])

func _esperar_fisica(n: int) -> void:
	for i in n:
		await get_tree().physics_frame

func _soltar_movimiento() -> void:
	for accion in ["arriba", "abajo", "izquierda", "derecha"]:
		Input.action_release(accion)

func _colocar_heroe(x: float, z: float) -> void:
	_soltar_movimiento()
	esquivando = false
	esquive_espera = 0.0
	direccion_actual = Vector3.ZERO
	direccion_fijada = Vector3.ZERO
	input_fijado = Vector2.ZERO
	heroe.velocity = Vector3.ZERO
	heroe.position = Vector3(x, 0, z)
	await get_tree().physics_frame
	await get_tree().physics_frame
	await get_tree().process_frame
	await get_tree().process_frame

## Para capturas y pruebas: entra al juego en el pueblo, sin la parte 1.
func _modo_pueblo_en_juego() -> void:
	en_menu_principal = false
	pausa_abierta = false
	controles_abierto = false
	esperando_accion = ""
	menu_principal.visible = false
	menu_pausa.visible = false
	menu_controles.visible = false
	get_viewport().gui_release_focus()
	_modo_pueblo()

## Para capturas: deja a Elián dentro de la tienda de Vellambre (y abre el panel si se pide).
func _preparar_tienda_para_captura(luntos_captura: int, con_panel: bool) -> void:
	_modo_pueblo_en_juego()
	luntos = luntos_captura
	en_tienda = true
	heroe.position = TIENDA_INT + Vector3(0, 0, 1.9)
	_reiniciar_camara()
	camara_dist_meta = 10.5
	camara_dist = 10.5
	camara_centro = heroe.position + Vector3(0, 1.2, 0)
	_actualizar_camara(0.0)
	_actualizar_hud()
	if con_panel:
		_abrir_tienda()

## Para capturas: entra directo al cuarto de Elián y quita el fundido negro.
func _entrar_parte_1_para_captura() -> void:
	en_menu_principal = false
	pausa_abierta = false
	controles_abierto = false
	menu_principal.visible = false
	menu_pausa.visible = false
	menu_controles.visible = false
	get_viewport().gui_release_focus()
	_iniciar_parte_1()
	_cortar_fundido()

## Para capturas y pruebas: deja a Elián despierto y con el control, en la etapa "bajar".
func _saltar_despertar() -> void:
	figura.visible = true
	if guion_activo:
		_terminar_guion()
	if etapa != "bajar":
		etapa = "bajar"
		_poner_mision("Baja a la cocina")

## ¿Queda algún mercader de los de antes en la calle? (ya no debe haber ninguno)
func _hay_mercader_en_calle() -> bool:
	for g in gente:
		if g[3]:
			return true
	return false

## Posición de un artículo en datos.tienda ("franger", "pocion"...); -1 si no está.
func _indice_articulo(id: String) -> int:
	for i in datos.tienda.size():
		if str(datos.tienda[i].id) == id:
			return i
	return -1

## Ruta del dibujo que lleva puesto el héroe (para comprobar ropa de dormir / ropa de salir).
func _ruta_ropa_heroe() -> String:
	var cuadro := dibujo_heroe.sprite_frames.get_frame_texture("idle_abajo", 0) as AtlasTexture
	return cuadro.atlas.resource_path if cuadro != null else ""

func _ruta_ropa_cenital() -> String:
	if dibujo_cenital == null:
		return ""
	var cuadro := dibujo_cenital.sprite_frames.get_frame_texture("idle_abajo", 0) as AtlasTexture
	return cuadro.atlas.resource_path if cuadro != null else ""

## ¿Todas las personas (héroe, madre, padre, tendero) tienen visible el dibujo que toca?
func _cenitales_al_dia(cenital: bool) -> bool:
	if dibujos_cenitales.size() < 4:
		return false
	for par in dibujos_cenitales:
		if par[0].visible != (not cenital) or par[1].visible != cenital:
			return false
	return true

## ¿Están todas las piezas de una lista ocultas / visibles? (para las pruebas de la vista cenital)
func _techos_ocultos(lista: Array) -> bool:
	if lista.is_empty():
		return false
	for n in lista:
		if n.visible:
			return false
	return true

func _techos_visibles(lista: Array) -> bool:
	if lista.is_empty():
		return false
	for n in lista:
		if not n.visible:
			return false
	return true

func _prueba() -> void:
	print("PRUEBA: inicio")
	ruta_controles = "user://controles_prueba.cfg"
	if FileAccess.file_exists(ruta_controles):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta_controles))
	await get_tree().physics_frame
	await get_tree().physics_frame

	# 0) Menú principal estilo PC
	_comprobar("menú: aparece al abrir el juego", en_menu_principal and menu_principal.visible and not menu_pausa.visible and not menu_controles.visible, "")
	_comprobar("menú: tiene Jugar, Controles y Salir", b_jugar.text == "Jugar" and b_controles_menu.text == "Controles" and b_salir.text == "Salir", "")
	var px0 := heroe.position.x
	Input.action_press("derecha")
	await _esperar_fisica(6)
	Input.action_release("derecha")
	_comprobar("menú: el héroe no se mueve mientras está el menú", absf(heroe.position.x - px0) < 0.01, "dx=%.2f" % (heroe.position.x - px0))

	# 0.1) Controles que se pueden cambiar
	_abrir_controles("principal")
	_comprobar("controles: abre desde el menú principal", controles_abierto and menu_controles.visible and not menu_principal.visible, "")
	_comprobar("controles: muestra las acciones", botones_controles.size() == ACCIONES_CONTROLES.size() and botones_controles.has("esquivar") and botones_controles.has("cambiar_camara"), "%d acciones" % botones_controles.size())
	var ev_l := InputEventKey.new()
	ev_l.set("physical_keycode", KEY_L)
	ev_l.pressed = true
	_asignar_tecla("hablar", ev_l)
	var tiene_l := false
	for e in InputMap.action_get_events("hablar"):
		if e is InputEventKey and int(e.physical_keycode) == KEY_L:
			tiene_l = true
	_comprobar("controles: se puede cambiar una tecla (Hablar → L)", tiene_l and _texto_accion("hablar").contains("L") and not _texto_accion("hablar").contains("F"), _texto_accion("hablar"))
	_asignar_boton("esquivar", 2)
	_comprobar("controles: se puede cambiar a un botón del mando (Esquivar → X)", _texto_accion("esquivar").contains("Mando: X") and _texto_accion("esquivar").contains("Shift"), _texto_accion("esquivar"))
	# Guardar y recuperar
	_asignar_tecla("hablar", ev_l)
	_aplicar_defectos()
	_comprobar("controles: volver a los de fábrica en memoria devuelve F", _texto_accion("hablar").contains("F") and not _texto_accion("hablar").contains("L"), _texto_accion("hablar"))
	_cargar_controles()
	_comprobar("controles: los cambios se guardan y se recuperan", _texto_accion("hablar").contains("L"), _texto_accion("hablar"))
	_restablecer_controles()
	_comprobar("controles: Restablecer deja todo como al principio", _texto_accion("hablar").contains("F") and _texto_accion("esquivar").contains("Shift") and _texto_accion("esquivar").contains("Mando: B"), _texto_accion("esquivar"))
	_cerrar_controles()
	_comprobar("controles: Volver regresa al menú principal", not controles_abierto and menu_principal.visible and en_menu_principal, "")

	# 0.2) Jugar: ahora empieza la parte 1 de "El inicio"
	_empezar_partida()
	_comprobar("menú: Jugar empieza la partida", not en_menu_principal and not menu_principal.visible and _en_partida(), "")
	_comprobar("parte 1: empieza en el cuarto, con Elián dormido y ropa de dormir", etapa == "despertar" and not figura.visible and pajama and guion_activo and luntos == 0, "etapa=%s" % etapa)
	_comprobar("parte 1: empieza con el dibujo de la ropa de dormir", _ruta_ropa_heroe().contains("heroe_dormir"), _ruta_ropa_heroe())
	_comprobar("parte 1: el dibujo cenital también cambia a la ropa de dormir", _ruta_ropa_cenital().contains("heroe_dormir_cenital"), _ruta_ropa_cenital())
	_comprobar("parte 1: la pantalla empieza negra y se aclara", fundido.color.a > 0.5, "alpha=%.2f" % fundido.color.a)
	_comprobar("parte 1: Elián está acostado en su cama", heroe.position.is_equal_approx(CASA + Vector3(CAMA_LOCAL.x, LOFT_ALTURA, CAMA_LOCAL.y)), str(heroe.position))
	_comprobar("parte 1: la primera frase es la narración", caja_dialogo.visible and nombre_dialogo.text == "NARRACIÓN" and texto_dialogo.text.begins_with("Elián sigue dormido"), texto_dialogo.text)
	var x_guion := heroe.position.x
	Input.action_press("derecha")
	await _esperar_fisica(6)
	Input.action_release("derecha")
	_comprobar("parte 1: durante el guion el jugador no mueve a Elián", absf(heroe.position.x - x_guion) < 0.01, "dx=%.2f" % (heroe.position.x - x_guion))
	_pulsar_hablar()
	_comprobar("parte 1: el padre lo llama desde otra habitación", nombre_dialogo.text.begins_with("PADRE") and texto_dialogo.text.begins_with("¡Elián!"), texto_dialogo.text)
	_pulsar_hablar()
	_pulsar_hablar()
	_pulsar_hablar()
	_comprobar("parte 1: sale la pregunta con dos opciones", opciones_abiertas and caja_opciones.visible and opciones_actuales.size() == 2, "%d opciones" % opciones_actuales.size())
	_comprobar("parte 1: la primera opción está marcada", etiquetas_opciones.size() == 2 and etiquetas_opciones[0].text.begins_with("›"), etiquetas_opciones[0].text)
	var ev_abajo := InputEventKey.new()
	ev_abajo.keycode = KEY_DOWN
	ev_abajo.pressed = true
	_input(ev_abajo)
	_comprobar("parte 1: las opciones se mueven con ↓", opcion_actual == 1, "opción=%d" % opcion_actual)
	var ev_uno := InputEventKey.new()
	ev_uno.keycode = KEY_1
	ev_uno.pressed = true
	_input(ev_uno)
	_comprobar("parte 1: la opción A sigue su rama", not opciones_abiertas and not caja_opciones.visible and texto_dialogo.text.begins_with("¿Y por qué sigues acostado?"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: Elián contesta con la manta", nombre_dialogo.text == "ELIÁN" and texto_dialogo.text.begins_with("Es que la manta"), texto_dialogo.text)
	_pulsar_hablar()
	_pulsar_hablar()
	_comprobar("parte 1: Elián se levanta y ya se le ve", figura.visible and nombre_dialogo.text == "NARRACIÓN", texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: al terminar el guion vuelve el control y sale la misión", not guion_activo and not hablando and etapa == "bajar" and mision_panel.visible and mision_texto.text == "Baja a la cocina", "etapa=%s" % etapa)
	_comprobar("parte 1: la misión está arriba a la izquierda", mision_panel.position.x < 60 and mision_panel.position.y < 60, str(mision_panel.position))

	# La otra opción (B) también funciona y termina igual.
	_iniciar_parte_1()
	_cortar_fundido()
	for i in 4:
		_pulsar_hablar()
	_mover_opcion(-1)
	_comprobar("parte 1: con ↑ desde la primera opción se pasa a la última", opcion_actual == 1, "opción=%d" % opcion_actual)
	_pulsar_hablar()
	_comprobar("parte 1: la opción B sigue su rama", not opciones_abiertas and texto_dialogo.text.begins_with("Exactamente"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: la rama B también termina con Elián levantándose", figura.visible and nombre_dialogo.text == "NARRACIÓN", texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: la rama B también deja la misión de bajar", not guion_activo and etapa == "bajar" and mision_texto.text == "Baja a la cocina", "etapa=%s" % etapa)

	# Con la misión de bajar, la puerta y el armario todavía no dejan avanzar.
	await _colocar_heroe(CASA.x + PUERTA_LOCAL.x, CASA.z + PUERTA_LOCAL.y)
	await get_tree().process_frame
	_comprobar("parte 1: junto a la puerta sale el aviso de salir", aviso.visible and aviso.text.contains("salir de casa"), aviso.text)
	_pulsar_hablar()
	_comprobar("parte 1: antes de ver a mamá, la puerta está bloqueada", hablando and texto_dialogo.text.begins_with("Primero voy a ver qué quiere mamá"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: la línea corta se cierra con F", not hablando and not caja_dialogo.visible, "")
	await _colocar_heroe(CASA.x + ARMARIO_LOCAL.x, CASA.z + ARMARIO_LOCAL.y)
	await get_tree().process_frame
	_comprobar("parte 1: junto al armario sale el aviso de abrirlo", aviso.visible and aviso.text.contains("abrir el armario"), aviso.text)
	_pulsar_hablar()
	_comprobar("parte 1: el armario está bloqueado antes de hablar con mamá", hablando and texto_dialogo.text.begins_with("Todavía no"), texto_dialogo.text)
	_pulsar_hablar()

	# El jugador baja las escaleras hasta la cocina.
	await _colocar_heroe(CASA.x + 6.3, CASA.z - 0.6)
	_comprobar("casa: el cuarto está a 1.2 de altura", absf(heroe.position.y - LOFT_ALTURA) < 0.01, "y=%.2f" % heroe.position.y)
	camara_yaw_meta = 0.0
	camara_yaw = 0.0
	Input.action_press("abajo")
	var alturas := {}
	for i in 140:
		await get_tree().physics_frame
		alturas[int(round(heroe.position.y * 10.0))] = true
		if guion_activo:
			break
	Input.action_release("abajo")
	_comprobar("casa: la escalera tiene los 5 escalones", alturas.has(10) and alturas.has(8) and alturas.has(6) and alturas.has(4) and alturas.has(2), str(alturas.keys()))
	_comprobar("casa: al bajar se llega a la cocina (altura 0)", absf(heroe.position.y) < 0.01 and _altura_suelo(heroe.position) < 0.01, "y=%.2f" % heroe.position.y)
	_comprobar("parte 1: al entrar a la cocina empieza su diálogo", guion_activo and cocina_vista and texto_dialogo.text.begins_with("Elián entra a la cocina"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: mamá pide un franger", nombre_dialogo.text == "MADRE" and texto_dialogo.text.contains("franger"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: Elián dice que ya va", nombre_dialogo.text == "ELIÁN" and texto_dialogo.text == "Claro, mamá, ya voy.", texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: mamá lo manda a cambiarse antes de darle el dinero", nombre_dialogo.text == "MADRE" and texto_dialogo.text.contains("cambiarte"), texto_dialogo.text)
	_comprobar("parte 1: en la cocina todavía no hay dinero", luntos == 0 and not dinero_dado, "luntos=%d" % luntos)
	_pulsar_hablar()
	_comprobar("parte 1: el padre lee la noticia del pueblo desaparecido", nombre_dialogo.text.begins_with("PADRE") and texto_dialogo.text.contains("pueblo entero"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: Elián pregunta por el pueblo entero", nombre_dialogo.text == "ELIÁN" and texto_dialogo.text == "¿Un pueblo entero?", texto_dialogo.text)
	_pulsar_hablar()
	_pulsar_hablar()
	_comprobar("parte 1: mamá recuerda que la tienda está junto a la plaza", nombre_dialogo.text == "MADRE" and texto_dialogo.text.contains("don Isidro"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 1: la nueva misión es ir al cuarto a cambiarse", not guion_activo and etapa == "cambiar" and mision_texto.text == "Ve a tu cuarto y cámbiate", "etapa=%s" % etapa)
	_comprobar("parte 1: al salir de la cocina sigue sin dinero", luntos == 0 and not dinero_dado, "luntos=%d" % luntos)

	# La puerta sigue bloqueada hasta cambiarse de ropa.
	await _colocar_heroe(CASA.x + PUERTA_LOCAL.x, CASA.z + PUERTA_LOCAL.y)
	await get_tree().process_frame
	_pulsar_hablar()
	_comprobar("parte 1: en ropa de dormir no deja salir", hablando and texto_dialogo.text.begins_with("Todavía estoy en ropa de dormir"), texto_dialogo.text)
	_pulsar_hablar()

	# Cerca del armario: aviso, fundido y ropa nueva.
	await _colocar_heroe(CASA.x + ARMARIO_LOCAL.x, CASA.z + ARMARIO_LOCAL.y)
	await get_tree().process_frame
	_comprobar("parte 1: junto al armario sale «abrir el armario»", aviso.visible and aviso.text.contains("abrir el armario"), aviso.text)
	_pulsar_hablar()
	_comprobar("parte 1: el armario empieza el cambio de ropa", cambiando_ropa and transicion, "")
	var x_antes := heroe.position.x
	Input.action_press("derecha")
	await _esperar_fisica(10)
	Input.action_release("derecha")
	_comprobar("parte 1: durante el cambio no se puede mover", absf(heroe.position.x - x_antes) < 0.01, "dx=%.2f" % (heroe.position.x - x_antes))
	_comprobar("parte 1: el cambio funde la pantalla a negro", fundido.color.a > 0.2, "alpha=%.2f" % fundido.color.a)
	var espera_cambio := 0
	while cambiando_ropa and espera_cambio < 240:
		await get_tree().physics_frame
		espera_cambio += 1
	_comprobar("parte 1: al volver de negro ya lleva ropa de salir", not cambiando_ropa and not pajama and etapa == "salir", "etapa=%s" % etapa)
	_comprobar("parte 1: la ropa de salir usa los dibujos de heroe/", _ruta_ropa_heroe().contains("/heroe/"), _ruta_ropa_heroe())
	_comprobar("parte 1: la nueva misión es ir a la tienda", mision_panel.visible and mision_texto.text == "Ve a la tienda y compra un franger", mision_texto.text)
	for i in 40:
		await get_tree().physics_frame
	_comprobar("parte 1: el fundido termina y se ve el juego", fundido.color.a < 0.1, "alpha=%.2f" % fundido.color.a)

	# Salir de casa: ya cambiado, al intentar salir mamá lo detiene y le da los 20 luntos.
	await _colocar_heroe(CASA.x + PUERTA_LOCAL.x, CASA.z + PUERTA_LOCAL.y)
	await get_tree().process_frame
	_comprobar("parte 1: ya cambiado, la puerta ofrece salir", aviso.visible and aviso.text.contains("salir de casa"), aviso.text)
	_comprobar("parte 1: antes de pulsar la puerta sigue sin dinero", luntos == 0 and not dinero_dado, "luntos=%d" % luntos)
	_pulsar_hablar()
	_comprobar("parte 1: al intentar salir sin dinero, mamá lo detiene", guion_activo and not transicion and texto_dialogo.text.begins_with("Pero muchacho, el dinero"), texto_dialogo.text)
	_comprobar("parte 1: todavía no aparece el dinero en el marcador", luntos == 0 and etiqueta_luntos.text == "0", etiqueta_luntos.text)
	_pulsar_hablar()
	_comprobar("parte 2: la nota dice que aparecen 20 luntos", nombre_dialogo.text == "NARRACIÓN" and texto_dialogo.text == "En el marcador aparecen 20 luntos.", texto_dialogo.text)
	_comprobar("parte 2: el marcador muestra 20 junto a la moneda", luntos == 20 and dinero_dado and etiqueta_luntos.text == "20" and icono_luntos.texture != null, etiqueta_luntos.text)
	_pulsar_hablar()
	_comprobar("parte 2: tras el dinero Elián sigue en casa con el control", not guion_activo and not hablando and etapa == "salir" and not transicion and heroe.position.distance_to(CASA + Vector3(PUERTA_LOCAL.x, 0, PUERTA_LOCAL.y)) < 0.1, "etapa=%s" % etapa)
	_pulsar_hablar()
	_comprobar("parte 2: al pulsar otra vez la puerta empieza el fundido al pueblo", transicion and etapa == "salir", "etapa=%s" % etapa)
	var espera_salir := 0
	while (transicion or etapa == "salir") and espera_salir < 240:
		await get_tree().physics_frame
		espera_salir += 1
	_comprobar("parte 2: Elián aparece en Robledal", etapa == "fuera" and heroe.position.distance_to(Vector3(datos.inicio.x, 0, datos.inicio.y)) < 0.1, "etapa=%s pos=%s" % [etapa, str(heroe.position)])
	_comprobar("parte 2: sale por la puerta de su casa, no en mitad del pueblo", heroe.position.distance_to(CASA_PUEBLO + Vector3(0, 0, 1.1)) < 0.1 and not _en_casa(heroe.position - CASA), str(heroe.position))
	_comprobar("parte 2: el inicio del pueblo es la puerta de su casa", Vector2(datos.inicio.x, datos.inicio.y).distance_to(Vector2(CASA_PUEBLO.x, CASA_PUEBLO.z + 1.1)) < 0.05, str(datos.inicio))
	_comprobar("parte 2: su casa del pueblo tiene techo, chimenea y humo", get_node_or_null("CasaElianPueblo") != null and humo_chimenea.size() >= 3, str(humo_chimenea.size()))
	_comprobar("parte 2: la misión es ir a la tienda con una pista sin dirección exacta", mision_panel.visible and mision_texto.text == "Ve a la tienda y compra un franger" and mision_nota.visible and mision_nota.text.contains("plaza") and mision_nota.text.contains("toldo de rayas"), mision_nota.text)
	_comprobar("parte 2: ya no sale el cartel de fin de la parte 1", not noticia.visible, noticia.text)
	for i in 40:
		await get_tree().physics_frame
	_comprobar("parte 2: el fundido de salida termina", fundido.color.a < 0.1, "alpha=%.2f" % fundido.color.a)

	# --- Parte 2: tienda de Vellambre, franger y encapuchado ---
	_comprobar("parte 2: ya no hay vendedor en la calle", not _hay_mercader_en_calle(), "")
	_comprobar("parte 2: el encapuchado no se ve todavía", nodo_encapuchado != null and not nodo_encapuchado.visible, "")
	await _colocar_heroe(TIENDA_POS.x, TIENDA_POS.z + 0.9)
	await get_tree().process_frame
	_comprobar("parte 2: junto a la puerta de la tienda sale el aviso de entrar", aviso.visible and aviso.text.contains("entrar en la tienda de Vellambre"), aviso.text)
	_pulsar_hablar()
	_comprobar("parte 2: al entrar arranca el fundido corto", transicion, "")
	var espera_tienda := 0
	while (transicion or not en_tienda) and espera_tienda < 240:
		await get_tree().physics_frame
		espera_tienda += 1
	_comprobar("parte 2: Elián está dentro de la tienda", en_tienda and heroe.position.distance_to(TIENDA_INT + Vector3(0, 0, 2.1)) < 0.1, str(heroe.position))
	await _colocar_heroe(TIENDA_INT.x, TIENDA_INT.z + TIENDA_ATENDER_LOCAL.y)
	await get_tree().process_frame
	_comprobar("parte 2: ante el mostrador sale el aviso de hablar con don Isidro", aviso.visible and aviso.text.contains("don Isidro"), aviso.text)
	_pulsar_hablar()
	_comprobar("parte 2: don Isidro lo recibe en la tienda de Vellambre", guion_activo and texto_dialogo.text.begins_with("Elián entra a la tienda de Vellambre"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 2: Isidro le da la bienvenida", nombre_dialogo.text == "ISIDRO" and texto_dialogo.text.begins_with("Bienvenido, Elián"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 2: Elián pide un franger", nombre_dialogo.text == "NARRACIÓN" and texto_dialogo.text.contains("franger"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 2: Isidro dice que el frasco cuesta 15 luntos", nombre_dialogo.text == "ISIDRO" and texto_dialogo.text.contains("15 luntos"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 2: al terminar el diálogo se abre la tienda de Vellambre", tienda_abierta and panel_tienda.visible and titulo_tienda.text == "Tienda de Vellambre" and not guion_activo, titulo_tienda.text)
	_comprobar("parte 2: el panel de la tienda muestra 20 junto a la moneda", etiqueta_tienda_luntos.text == "20" and icono_tienda_luntos.texture != null and luntos == 20, etiqueta_tienda_luntos.text)
	var indice_franger := _indice_articulo("franger")
	_comprobar("parte 2: el frasco de franger está en venta por 15", indice_franger >= 0 and int(datos.tienda[indice_franger].precio) == 15, str(indice_franger))
	_comprar(indice_franger)
	_comprobar("parte 2: comprar el franger baja de 20 a 5 luntos", luntos == 5 and int(mochila.get("franger", 0)) == 1 and franger_comprado and etiqueta_luntos.text == "5" and etiqueta_tienda_luntos.text == "5", "luntos=%d" % luntos)
	_comprobar("parte 2: el mensaje dice que quedan 5 luntos", mensaje_tienda.text.contains("franger") and mensaje_tienda.text.contains("5 luntos"), mensaje_tienda.text)
	_comprar(indice_franger)
	_comprobar("parte 2: no deja comprar otro franger ni se lleva el dinero", luntos == 5 and int(mochila.get("franger", 0)) == 1 and mensaje_tienda.text.begins_with("Ya tienes"), mensaje_tienda.text)
	_cerrar_tienda()
	_comprobar("parte 2: al cerrar la tienda, Elián da las gracias", not tienda_abierta and guion_activo and texto_dialogo.text.begins_with("Elián toma el frasco"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 2: Isidro se despide y saluda a su madre", nombre_dialogo.text == "ISIDRO" and texto_dialogo.text.begins_with("¡Que aproveche!"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 2: tras la despedida vuelve el control", not guion_activo and not hablando and en_tienda, "")
	await _colocar_heroe(TIENDA_INT.x, TIENDA_INT.z + TIENDA_SALIDA_LOCAL.y)
	await get_tree().process_frame
	_comprobar("parte 2: en el felpudo de salida sale el aviso de salir", aviso.visible and aviso.text.contains("salir de la tienda"), aviso.text)
	_pulsar_hablar()
	var espera_salir_tienda := 0
	while (transicion or en_tienda or not guion_activo) and espera_salir_tienda < 240:
		await get_tree().physics_frame
		espera_salir_tienda += 1
	_comprobar("parte 2: al salir, Elián vuelve a la puerta de la tienda", not en_tienda and heroe.position.distance_to(Vector3(TIENDA_POS.x, 0, TIENDA_POS.z + 1.15)) < 0.1, str(heroe.position))
	_comprobar("parte 2: aparece el encapuchado delante de la tienda", guion_activo and nodo_encapuchado.visible and not encapuchado_visto, "")
	_comprobar("parte 2: la narración describe al encapuchado", nombre_dialogo.text == "NARRACIÓN" and texto_dialogo.text.begins_with("Elián ve a una persona extraña"), texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 2: al parpadear, el encapuchado ya no está", not nodo_encapuchado.visible and nombre_dialogo.text == "ELIÁN" and texto_dialogo.text == "Qué rara es la gente.", texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("parte 2: el encapuchado desaparece sin dejar nombre", not guion_activo and encapuchado_visto and not nodo_encapuchado.visible, "")
	_comprobar("parte 2: nueva misión: volver a casa con el franger", mision_panel.visible and mision_texto.text == "Vuelve a casa con el franger", mision_texto.text)
	_comprobar("parte 2: la nota avisa de que lo demás llega en la parte 3", mision_nota.visible and mision_nota.text.contains("parte 3"), mision_nota.text)
	for i in 40:
		await get_tree().physics_frame

	# --- Paso A: la puerta de la casa de Elián en Robledal ---
	await _colocar_heroe(TIENDA_POS.x, TIENDA_POS.z + 1.15)
	_reiniciar_camara()
	await get_tree().process_frame
	await get_tree().process_frame
	_comprobar("paso A: delante de la tienda no sale el aviso de entrar en casa", not _cerca_casa_exterior() and not aviso.text.contains("entrar en casa"), aviso.text)
	await _colocar_heroe(CASA_PUEBLO.x, CASA_PUEBLO.z + 1.1)
	await get_tree().process_frame
	await get_tree().process_frame
	_comprobar("paso A: junto a la puerta de su casa sale el aviso de entrar", aviso.visible and aviso.text.contains("entrar en casa"), aviso.text)
	_pulsar_hablar()
	_comprobar("paso A: al pulsar F empieza el fundido corto para entrar en casa", transicion and not _en_casa(heroe.position - CASA), "")
	var espera_entrar := 0
	while (transicion or not _en_casa(heroe.position - CASA)) and espera_entrar < 240:
		await get_tree().physics_frame
		espera_entrar += 1
	_comprobar("paso A: Elián entra en el interior de su casa", etapa == "fuera" and _en_casa(heroe.position - CASA) and heroe.position.distance_to(CASA + Vector3(PUERTA_LOCAL.x, 0.0, PUERTA_LOCAL.y - 0.9)) < 0.1 and not en_tienda, str(heroe.position))
	_comprobar("paso A: dentro de casa la cámara pasa a cenital y el techo se oculta", camara_cenital > 0.99 and absf(camara.fov - FOV_CENITAL) < 0.01 and _techos_ocultos(techos_casa) and _techos_visibles(techos_tienda), "fov=%.1f" % camara.fov)
	_comprobar("paso A: entrar a casa no cambia la misión de volver con el franger", mision_panel.visible and mision_texto.text == "Vuelve a casa con el franger" and mision_nota.text.contains("parte 3"), mision_texto.text)
	_comprobar("paso A: dentro de casa sigue con el franger y los 5 luntos", int(mochila.get("franger", 0)) == 1 and luntos == 5 and franger_comprado, "luntos=%d" % luntos)
	await get_tree().process_frame
	await get_tree().process_frame
	_comprobar("paso A: dentro, junto a la puerta, sale el aviso de salir de casa", aviso.visible and aviso.text.contains("salir de casa"), aviso.text)
	_pulsar_hablar()
	_comprobar("paso A: al pulsar F empieza el fundido corto para salir a la calle", transicion, "")
	var espera_salir_casa := 0
	while (transicion or _en_casa(heroe.position - CASA)) and espera_salir_casa < 240:
		await get_tree().physics_frame
		espera_salir_casa += 1
	_comprobar("paso A: al salir vuelve a la puerta de su casa en Robledal", etapa == "fuera" and not _en_casa(heroe.position - CASA) and heroe.position.distance_to(CASA_PUEBLO + Vector3(0, 0, 1.1)) < 0.1, str(heroe.position))
	_comprobar("paso A: fuera vuelve la cámara normal y el techo se ve", camara_cenital < 0.01 and absf(camara.fov - FOV_EXTERIOR) < 0.01 and _techos_visibles(techos_casa) and _techos_visibles(techos_tienda), "fov=%.1f dist=%.2f" % [camara.fov, camara_dist])
	_comprobar("paso A: la misión de volver con el franger sigue puesta al salir", mision_panel.visible and mision_texto.text == "Vuelve a casa con el franger", mision_texto.text)
	for i in 40:
		await get_tree().physics_frame

	# De aquí en adelante se prueban las cosas del pueblo de antes (como estaban).
	_modo_pueblo()
	_comprobar("pueblo: el modo de pruebas vuelve al inicio y a los 30 luntos", etapa == "fuera" and heroe.position.is_equal_approx(Vector3(datos.inicio.x, 0, datos.inicio.y)) and luntos == 30 and not mision_panel.visible, "luntos=%d" % luntos)

	# 1) Movimiento fluido y relativo a la cámara
	await _colocar_heroe(datos.inicio.x, datos.inicio.y)
	modo_camara = ModoCama.LIBRE
	_actualizar_etiqueta_camara()
	camara_yaw_meta = 0.0
	camara_yaw = 0.0
	camara_dist_meta = 9.5
	camara_dist = 9.5
	_actualizar_camara(0.0)
	await _esperar_fisica(2)
	_comprobar("cámara: W con la cámara normal va hacia el fondo", _a_mundo(Vector2(0, -1), 0.0).is_equal_approx(Vector3(0, 0, -1)), "")
	_comprobar("cámara: W con la cámara girada 90° va hacia donde mira la cámara", _a_mundo(Vector2(0, -1), PI / 2.0).is_equal_approx(Vector3(-1, 0, 0)), "")
	_comprobar("cámara: D con la cámara girada 90° va a la derecha de la pantalla", _a_mundo(Vector2(1, 0), PI / 2.0).is_equal_approx(Vector3(0, 0, -1)), "")
	var x0 := heroe.position.x
	Input.action_press("derecha")
	await _esperar_fisica(2)
	var v_temprana := heroe.velocity.length()
	_comprobar("movimiento: acelera gradual", v_temprana > 0.1 and v_temprana < VELOCIDAD, "v=%.2f" % v_temprana)
	await _esperar_fisica(25)
	var avanzado := heroe.position.x - x0
	_comprobar("movimiento: camina a la derecha", avanzado > 1.0, "avanzó %.2f" % avanzado)
	var v_antes := heroe.velocity.length()
	Input.action_release("derecha")
	await _esperar_fisica(2)
	var v_despues := heroe.velocity.length()
	_comprobar("movimiento: frena con inercia", v_despues < v_antes and v_despues > 0.0, "v %.2f -> %.2f" % [v_antes, v_despues])
	await _esperar_fisica(10)
	_comprobar("movimiento: se detiene al final", heroe.velocity.length() < 0.05, "v=%.2f" % heroe.velocity.length())

	# 1.1) Movimiento relativo a la cámara de verdad (cámara girada 90°)
	await _colocar_heroe(24, 23)
	camara_yaw_meta = PI / 2.0
	camara_yaw = PI / 2.0
	_actualizar_camara(0.0)
	Input.action_press("arriba")
	await _esperar_fisica(30)
	Input.action_release("arriba")
	var dx := heroe.position.x - 24.0
	var dz := heroe.position.z - 23.0
	_comprobar("movimiento: con la cámara girada, W va hacia donde mira la cámara", dx < -1.0 and absf(dz) < 0.8, "dx=%.2f dz=%.2f" % [dx, dz])
	await _esperar_fisica(12)

	# 2) Cámara: gira y hace zoom
	await _colocar_heroe(24, 23)
	camara_yaw_meta = 0.0
	camara_yaw = 0.0
	camara_dist_meta = 9.5
	camara_dist = 9.5
	_actualizar_camara(0.0)
	var cam0 := camara.global_position
	var yaw0 := camara_yaw_meta
	Input.action_press("camara_der")
	for i in 20:
		await get_tree().process_frame
	Input.action_release("camara_der")
	_comprobar("cámara: gira con las teclas", absf(camara_yaw_meta - yaw0) > 0.2, "yaw %.2f -> %.2f" % [yaw0, camara_yaw_meta])
	for i in 30:
		await get_tree().process_frame
	_comprobar("cámara: su posición cambia al girar", camara.global_position.distance_to(cam0) > 0.5, "")
	var d0 := camara_dist_meta
	_cambiar_zoom(-3.0)
	_comprobar("cámara: acerca con el zoom", camara_dist_meta < d0, "dist %.1f -> %.1f" % [d0, camara_dist_meta])
	for i in 30:
		await get_tree().process_frame
	_comprobar("cámara: el zoom llega suave", absf(camara_dist - camara_dist_meta) < 0.8, "dist real %.1f" % camara_dist)
	_cambiar_zoom(50.0)
	_comprobar("cámara: el zoom tiene límite", camara_dist_meta <= DIST_MAX, "dist meta %.1f" % camara_dist_meta)

	# 2.05) Cámara cenital en interiores: casa y tienda; fuera sigue la de siempre.
	await _colocar_heroe(24, 23)
	_reiniciar_camara()
	_comprobar("cámara: en la plaza abierta es la de siempre (sin cenital)", camara_cenital < 0.01 and absf(camara.fov - FOV_EXTERIOR) < 0.01 and camara_dist > 8.5, "dist=%.2f fov=%.1f" % [camara_dist, camara.fov])
	_comprobar("cámara: fuera los techos de casa y tienda están visibles", _techos_visibles(techos_casa) and _techos_visibles(techos_tienda), "")
	_comprobar("cámara: fuera el fondo exterior se ve verde", suelo_afuera != null and suelo_afuera.material_override == mat_afuera and mat_afuera.albedo_color.is_equal_approx(COLOR_AFUERA), "")
	_comprobar("cámara: en la plaza la etiqueta no dice cenital", not etiqueta_camara.text.contains("cenital"), etiqueta_camara.text)
	_comprobar("dibujo: fuera cada persona usa su dibujo de pie (no el cenital)", dibujo_heroe.visible and dibujo_cenital != null and not dibujo_cenital.visible and _cenitales_al_dia(false), "%d personas" % dibujos_cenitales.size())

	# Dentro de casa: cámara fija por cuarto, empinada, FOV bajo y techo oculto.
	await _colocar_heroe(CASA.x + 1.5, CASA.z + 3.8)
	_reiniciar_camara()
	var centro_casa := CASA + CENTRO_CENITAL_CASA
	var dir_casa := (camara.global_position - centro_casa).normalized()
	_comprobar("cámara: dentro de casa se activa la cenital", camara_cenital > 0.99 and absf(camara.fov - FOV_CENITAL) < 0.01, "cenital=%.2f fov=%.1f" % [camara_cenital, camara.fov])
	_comprobar("cámara: en casa mira desde arriba en ángulo empinado (70–78°)", dir_casa.y > 0.93 and dir_casa.y < 0.98 and absf(camara_yaw) < 0.001, "altura=%.2f yaw=%.2f" % [dir_casa.y, camara_yaw])
	_comprobar("cámara: en casa el techo y las vigas están ocultos", _techos_ocultos(techos_casa) and techos_casa.size() >= 5 and _techos_visibles(techos_tienda), "%d piezas" % techos_casa.size())
	_comprobar("cámara: en cenital el fondo exterior se pone negro", suelo_afuera != null and mat_afuera_negro != null and suelo_afuera.material_override == mat_afuera_negro and mat_afuera_negro.albedo_color.is_equal_approx(COLOR_AFUERA_CENITAL) and mat_afuera_negro.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED, "")
	_comprobar("cámara: en casa la etiqueta dice cenital", etiqueta_camara.text.contains("cenital"), etiqueta_camara.text)
	_comprobar("dibujo: en cenital se usa el dibujo visto desde arriba (Elián, madre, padre y tendero)", not dibujo_heroe.visible and dibujo_cenital.visible and _cenitales_al_dia(true), "%d personas" % dibujos_cenitales.size())
	_comprobar("dibujo cenital: Elián va tumbado en el suelo con sus animaciones de cenital", absf(dibujo_cenital.rotation.x + PI / 2.0) < 0.01 and dibujo_cenital.position.y < 0.1 and dibujo_cenital.sprite_frames.has_animation("andar_arriba") and dibujo_cenital.sprite_frames.has_animation("idle_lado"), "rot=%.2f y=%.2f" % [dibujo_cenital.rotation.x, dibujo_cenital.position.y])
	var pos_cam_casa := camara.global_position
	var pos_centro_casa := camara_centro
	# La cámara no se mueve aunque Elián pase de la cocina al cuarto (queda fija por cuarto).
	await _colocar_heroe(CASA.x - 1.0, CASA.z - 3.0)
	_reiniciar_camara()
	_comprobar("cámara: la cenital es fija por cuarto (no sigue al héroe)", camara.global_position.distance_to(pos_cam_casa) < 0.05 and camara_centro.distance_to(pos_centro_casa) < 0.05, "se movió %.2f" % camara.global_position.distance_to(pos_cam_casa))

	# En cenital los controles van según la pantalla y no se gira ni se hace zoom.
	await _colocar_heroe(CASA.x + 1.5, CASA.z + 3.8)
	_reiniciar_camara()
	var yaw_antes_int := camara_yaw_meta
	Input.action_press("camara_der")
	for i in 12:
		await get_tree().process_frame
	Input.action_release("camara_der")
	_comprobar("cámara: dentro de casa no se gira (Q/E o stick no la mueven)", absf(camara_yaw_meta - yaw_antes_int) < 0.001 and absf(camara_yaw) < 0.001, "yaw=%.2f" % camara_yaw)
	var dist_meta_antes_int := camara_dist_meta
	var rueda := InputEventMouseButton.new()
	rueda.button_index = MOUSE_BUTTON_WHEEL_DOWN
	rueda.pressed = true
	_unhandled_input(rueda)
	for i in 6:
		await get_tree().process_frame
	_comprobar("cámara: dentro de casa la rueda/zoom no cambia la vista", is_equal_approx(camara_dist_meta, dist_meta_antes_int) and absf(camara_dist - CAMARA_CASA_CENITAL) < 0.05 and absf(camara.fov - FOV_CENITAL) < 0.01, "dist=%.2f meta=%.2f" % [camara_dist, camara_dist_meta])
	_alternar_modo_camara()
	_comprobar("cámara: dentro de casa C no cambia a modo seguir", modo_camara == ModoCama.LIBRE and etiqueta_camara.text.contains("cenital"), etiqueta_camara.text)
	var hz0 := heroe.position.z
	var hx0 := heroe.position.x
	Input.action_press("arriba")
	await _esperar_fisica(12)
	_comprobar("dibujo cenital: mientras Elián camina al norte se anima el dibujo de arriba", dibujo_cenital.animation == "andar_arriba" and dibujo_cenital.is_playing(), "anim=%s" % dibujo_cenital.animation)
	Input.action_release("arriba")
	_comprobar("cámara: en cenital, arriba en pantalla (W) va al norte", heroe.position.z < hz0 - 0.35 and absf(heroe.position.x - hx0) < 0.06, "dz=%.2f dx=%.2f" % [heroe.position.z - hz0, heroe.position.x - hx0])
	await _esperar_fisica(20)
	hx0 = heroe.position.x
	hz0 = heroe.position.z
	Input.action_press("derecha")
	await _esperar_fisica(14)
	Input.action_release("derecha")
	_comprobar("cámara: en cenital, derecha en pantalla (D) va al este", heroe.position.x > hx0 + 0.35 and absf(heroe.position.z - hz0) < 0.15, "dx=%.2f dz=%.2f" % [heroe.position.x - hx0, heroe.position.z - hz0])
	await _esperar_fisica(8)

	# En la tienda: misma cámara cenital, con su propio encuadre y su techo oculto.
	en_tienda = true
	await _colocar_heroe(TIENDA_INT.x, TIENDA_INT.z + 1.9)
	_reiniciar_camara()
	_comprobar("cámara: dentro de la tienda también es cenital", camara_cenital > 0.99 and absf(camara.fov - FOV_CENITAL) < 0.01 and camara_centro.distance_to(TIENDA_INT + CENTRO_CENITAL_TIENDA) < 0.01, "fov=%.1f" % camara.fov)
	_comprobar("cámara: en la tienda el techo está oculto y el de casa se ve", _techos_ocultos(techos_tienda) and techos_tienda.size() >= 4 and _techos_visibles(techos_casa), "%d piezas" % techos_tienda.size())
	_comprobar("cámara: dentro de la tienda no sale el aviso de entrar", not _cerca_casa_exterior() and not _cerca_tienda_exterior(), "")
	_comprobar("dibujo: en la tienda también se usa el cenital (Isidro y Elián vistos desde arriba)", _cenitales_al_dia(true) and not dibujo_heroe.visible and dibujo_cenital.visible and dibujo_cenital.sprite_frames.has_animation("idle_abajo"), "")
	en_tienda = false
	await _colocar_heroe(24, 23)
	_reiniciar_camara()
	_comprobar("cámara: al volver a la calle todo vuelve a la cámara normal", camara_cenital < 0.01 and absf(camara.fov - FOV_EXTERIOR) < 0.01 and _techos_visibles(techos_tienda) and _techos_visibles(techos_casa), "fov=%.1f" % camara.fov)
	_comprobar("cámara: al volver a la calle el fondo exterior vuelve a verde", suelo_afuera != null and suelo_afuera.material_override == mat_afuera and mat_afuera.albedo_color.is_equal_approx(COLOR_AFUERA), "")
	_comprobar("dibujo: al volver a la calle vuelven los dibujos de pie", _cenitales_al_dia(false) and dibujo_heroe.visible and not dibujo_cenital.visible, "")

	# 2.06) Choque de cámara fuera: la casa de Elián la frena si se cruza.
	await _colocar_heroe(CASA_PUEBLO.x, CASA_PUEBLO.z - 7.6)
	_reiniciar_camara()
	_comprobar("cámara: fuera, la casa de Elián frena la cámara si se cruza", camara_cenital < 0.01 and camara_dist < 2.5, "dist=%.2f" % camara_dist)
	await _colocar_heroe(24, 23)
	_reiniciar_camara()
	_comprobar("cámara: en la plaza abierta no se acerca sola", camara_dist > 8.5, "dist=%.2f" % camara_dist)

	# 2.1) Modo seguir (tipo Mario 64): la cámara se coloca detrás del héroe
	await _colocar_heroe(24, 23)
	camara_yaw_meta = 0.0
	camara_yaw = 0.0
	camara_dist_meta = 9.5
	camara_dist = 9.5
	_actualizar_camara(0.0)
	_alternar_modo_camara()
	_comprobar("cámara: se cambia a modo seguir", modo_camara == ModoCama.SEGUIR and etiqueta_camara.text.contains("sigue"), etiqueta_camara.text)
	Input.action_press("derecha")
	await _esperar_fisica(40)
	_comprobar("cámara seguir: el héroe corre recto hacia la derecha (sin círculos)", heroe.position.x - 24.0 > 1.5 and absf(heroe.position.z - 23.0) < 0.05, "x=%.2f z=%.2f" % [heroe.position.x, heroe.position.z])
	_comprobar("cámara seguir: la cámara gira sola detrás del héroe", camara_yaw_meta < -0.6, "yaw=%.2f (detrás ≈ %.2f)" % [camara_yaw_meta, -PI / 2.0])
	Input.action_release("derecha")
	await _esperar_fisica(15)
	_alternar_modo_camara()
	_comprobar("cámara: se vuelve a modo libre", modo_camara == ModoCama.LIBRE and etiqueta_camara.text.contains("libre"), etiqueta_camara.text)

	# 2.2) Esquive
	await _colocar_heroe(24, 23)
	camara_yaw_meta = 0.0
	camara_yaw = 0.0
	_actualizar_camara(0.0)
	Input.action_press("derecha")
	await _esperar_fisica(2)
	var ex0 := heroe.position.x
	var ez0 := heroe.position.z
	var inicio_ok := _intentar_esquivar()
	_comprobar("esquive: se activa con Shift (o B del mando)", inicio_ok and esquivando, "")
	await _esperar_fisica(3)
	_comprobar("esquive: es más rápido que caminar", heroe.velocity.length() > VELOCIDAD + 1.0, "v=%.1f" % heroe.velocity.length())
	await _esperar_fisica(8)
	_comprobar("esquive: avanza en la dirección en que te mueves", heroe.position.x - ex0 > 1.0 and absf(heroe.position.z - ez0) < 0.05, "avanzó %.2f" % (heroe.position.x - ex0))
	_comprobar("esquive: hace un saltito (animación)", dibujo_heroe.position.y > dibujo_y_base + 0.02, "y=%.2f" % dibujo_heroe.position.y)
	Input.action_release("derecha")
	await _esperar_fisica(15)
	_comprobar("esquive: termina rápido y vuelve al suelo", not esquivando and absf(dibujo_heroe.position.y - dibujo_y_base) < 0.001, "espera=%.2f" % esquive_espera)
	_comprobar("esquive: no se puede repetir de inmediato", not _intentar_esquivar(), "espera=%.2f" % esquive_espera)
	await _esperar_fisica(40)
	_comprobar("esquive: se puede repetir después de la espera", _intentar_esquivar(), "")
	await _esperar_fisica(25)

	# 3) Pausa
	_abrir_pausa()
	_comprobar("pausa: se abre y tapa el juego", pausa_abierta and menu_pausa.visible and not _en_partida(), "")
	_pulsar_hablar()
	_comprobar("pausa: no deja hablar mientras está abierta", not hablando, "")
	_cerrar_pausa()
	_comprobar("pausa: Reanudar vuelve al juego", not pausa_abierta and not menu_pausa.visible and _en_partida(), "")

	# 4) Hablar con Marta, la aldeana
	await _colocar_heroe(21, 19.5)
	_pulsar_hablar()
	_comprobar("hablar: abre el diálogo", hablando and caja_dialogo.visible and texto_dialogo.text.begins_with("Buenos días"), texto_dialogo.text)
	var primera := texto_dialogo.text
	_pulsar_hablar()
	_comprobar("hablar: pasa a la segunda frase", hablando and texto_dialogo.text != primera and texto_dialogo.text != "", texto_dialogo.text)
	_pulsar_hablar()
	_comprobar("hablar: cierra al terminar", not hablando and not caja_dialogo.visible, "")

	# 5) Tienda con luntos (panel de la tienda de Vellambre)
	_abrir_tienda()
	_comprobar("tienda: abre la tienda de Vellambre", tienda_abierta and panel_tienda.visible and titulo_tienda.text == "Tienda de Vellambre", titulo_tienda.text)
	var l0 := luntos
	_comprar(2)
	_comprobar("tienda: compra escoba (25)", luntos == l0 - 25 and int(mochila["escoba"]) == 1, "luntos %d -> %d" % [l0, luntos])
	_comprar(0)
	_comprobar("tienda: compra poción (4)", luntos == l0 - 29 and int(mochila["pocion"]) == 1, "luntos=%d" % luntos)
	var l1 := luntos
	_comprar(0)
	_comprobar("tienda: no deja comprar sin luntos", luntos == l1 and mensaje_tienda.text.begins_with("No te alcanzan"), mensaje_tienda.text)
	_cerrar_tienda()
	_comprobar("tienda: cierra", not tienda_abierta and not panel_tienda.visible and not guion_activo, "")

	# 6) De la pausa se puede volver al menú principal
	_abrir_pausa()
	_volver_al_menu_principal()
	_comprobar("menú: desde la pausa se vuelve al menú principal y el héroe reaparece en el inicio", en_menu_principal and menu_principal.visible and not pausa_abierta and heroe.position.is_equal_approx(Vector3(datos.inicio.x, 0, datos.inicio.y)), "")
	_empezar_partida()

	# Limpieza: dejar los controles de fábrica y borrar el archivo de prueba
	_aplicar_defectos()
	_actualizar_botones_controles()
	if FileAccess.file_exists(ruta_controles):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ruta_controles))
	ruta_controles = "user://controles.cfg"

	print("PRUEBAS: %d OK, %d FALLOS" % [_ok, _fallos])
	get_tree().quit(0 if _fallos == 0 else 1)