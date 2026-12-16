## Menú de la prueba: elige uno de los tres estilos.
extends Control

func _ready() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color("#1b1630")
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var caja := VBoxContainer.new()
	caja.set_anchors_preset(Control.PRESET_CENTER)
	caja.position = Vector2(102, 30)
	caja.custom_minimum_size = Vector2(180, 0)
	caja.add_theme_constant_override("separation", 6)
	add_child(caja)
	var titulo := Label.new()
	titulo.text = "BEYOND THE CROWN"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 16)
	titulo.add_theme_color_override("font_color", Color("#f2cf73"))
	caja.add_child(titulo)
	var sub := Label.new()
	sub.text = "Prueba de estilo: el mismo pueblo en tres versiones"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 8)
	caja.add_child(sub)
	var opciones := [["1 · 2D tipo Minish Cap", "2d"], ["2 · 3D con texturas pixeladas", "pixel"], ["3 · Estilo PS2", "ps2"]]
	for o in opciones:
		var b := Button.new()
		b.text = o[0]
		b.add_theme_font_size_override("font_size", 10)
		b.pressed.connect(_ir.bind(o[1]))
		caja.add_child(b)
	caja.get_child(2).grab_focus()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ir="):
			Comun.auto = true
			_ir.call_deferred(a.substr(5))

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed:
		match e.physical_keycode:
			KEY_1: _ir("2d")
			KEY_2: _ir("pixel")
			KEY_3: _ir("ps2")

func _ir(estilo: String) -> void:
	if estilo == "2d":
		get_tree().change_scene_to_file("res://escenas/pueblo_2d.tscn")
	else:
		Comun.estilo_3d = estilo
		get_tree().change_scene_to_file("res://escenas/pueblo_3d.tscn")
