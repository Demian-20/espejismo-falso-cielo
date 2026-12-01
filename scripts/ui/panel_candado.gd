class_name PanelCandado
extends CanvasLayer
## Candado de combinación (Nivel 1, #77): 4 ruedas del 0 al 9.
##
## Teclado: izquierda/derecha eligen la rueda, arriba/abajo cambian el número,
## Enter (o E) prueba la combinación y Esc sale. También se usa con el mouse.
##
##   var codigo: String = await panel.pedir("ARCHIVERO C")   # "" si salió sin probar

signal terminado(codigo: String)

const DIGITOS := 4

var _ruedas: Array[Label] = []
var _marcos: Array[PanelContainer] = []
var _valores: Array[int] = []
var _actual: int = 0
var _titulo: Label
var _mensaje: Label
var _contenido: PanelContainer


func _ready() -> void:
	layer = 14
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.55)
	fondo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fondo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	_contenido = PanelContainer.new()
	_contenido.add_theme_stylebox_override("panel", EstiloUI.panel(3, 24))
	centro.add_child(_contenido)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 14)
	_contenido.add_child(columna)
	_titulo = EstiloUI.etiqueta("", 26, EstiloUI.NOMBRE)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(_titulo)
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 14)
	columna.add_child(fila)
	for i in DIGITOS:
		fila.add_child(_rueda(i))
		_valores.append(0)
	_mensaje = EstiloUI.etiqueta("", 16, EstiloUI.TENUE)
	_mensaje.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(_mensaje)
	var botones := HBoxContainer.new()
	botones.alignment = BoxContainer.ALIGNMENT_CENTER
	botones.add_theme_constant_override("separation", 12)
	columna.add_child(botones)
	var abrir := EstiloUI.boton("Abrir")
	abrir.alignment = HORIZONTAL_ALIGNMENT_CENTER
	abrir.custom_minimum_size = Vector2(140, 0)
	abrir.focus_mode = Control.FOCUS_NONE
	abrir.pressed.connect(_probar)
	botones.add_child(abrir)
	var salir := EstiloUI.boton("Salir")
	salir.alignment = HORIZONTAL_ALIGNMENT_CENTER
	salir.custom_minimum_size = Vector2(140, 0)
	salir.focus_mode = Control.FOCUS_NONE
	salir.pressed.connect(_salir)
	botones.add_child(salir)
	var ayuda := EstiloUI.etiqueta("Flechas: elegir y girar  ·  Enter: abrir  ·  Esc: salir", 14, EstiloUI.TENUE)
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(ayuda)


## Abre el candado y espera: regresa la combinación probada o "" si salió.
func pedir(titulo: String, mensaje: String = "") -> String:
	_titulo.text = titulo
	_mensaje.text = mensaje
	_actual = 0
	_refrescar()
	visible = true
	var codigo: String = await terminado
	return codigo


## La combinación que marcan las ruedas ahora, por ejemplo "0314".
func combinacion() -> String:
	var texto := ""
	for v in _valores:
		texto += str(v)
	return texto


## Gira la rueda `indice` `pasos` lugares (negativo hacia abajo).
func girar(indice: int, pasos: int) -> void:
	_valores[indice] = posmod(_valores[indice] + pasos, 10)
	Audio.reproducir("candado", -6.0, randf_range(0.95, 1.08))
	_refrescar()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa"):
		_salir()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("mover_izquierda"):
		_actual = posmod(_actual - 1, DIGITOS)
		_refrescar()
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("mover_derecha"):
		_actual = posmod(_actual + 1, DIGITOS)
		_refrescar()
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("mover_arriba"):
		girar(_actual, 1)
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("mover_abajo"):
		girar(_actual, -1)
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interactuar"):
		_probar()
	else:
		return
	get_viewport().set_input_as_handled()


func _probar() -> void:
	_cerrar(combinacion())


func _salir() -> void:
	_cerrar("")


func _cerrar(codigo: String) -> void:
	if not visible:
		return
	visible = false
	terminado.emit(codigo)


func _rueda(i: int) -> VBoxContainer:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 4)
	var arriba := _flecha("+", func() -> void: _actual = i; girar(i, 1))
	caja.add_child(arriba)
	var marco := PanelContainer.new()
	marco.custom_minimum_size = Vector2(64, 80)
	caja.add_child(marco)
	_marcos.append(marco)
	var numero := EstiloUI.etiqueta("0", 48, EstiloUI.TEXTO)
	numero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	numero.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	marco.add_child(numero)
	_ruedas.append(numero)
	caja.add_child(_flecha("-", func() -> void: _actual = i; girar(i, -1)))
	return caja


func _flecha(texto: String, accion: Callable) -> Button:
	var b := EstiloUI.boton(texto)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(accion)
	return b


func _refrescar() -> void:
	for i in DIGITOS:
		_ruedas[i].text = str(_valores[i])
		var estilo := EstiloUI.panel(3 if i == _actual else 1, 4)
		estilo.bg_color = EstiloUI.FONDO_RESALTE if i == _actual else EstiloUI.FONDO_CLARO
		if i != _actual:
			estilo.border_color = EstiloUI.FONDO_CLARO
		_marcos[i].add_theme_stylebox_override("panel", estilo)
