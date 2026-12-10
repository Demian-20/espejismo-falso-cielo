extends Node2D
## Escena de la Plaza Zaragoza. Cambia el ambiente sonoro según la etapa del prólogo:
## tarde, noche y persecución. El issue #9 solo tiene que cambiar GameState.etapa_prologo.

const VOZ_NARRADOR := 1.15
const VOZ_MATEO := 0.98
const VOZ_VALERIA := 1.32
const VOZ_ANTONIO := 0.78

## Hasta dónde llega la cámara: el arte de la plaza sin el archivo de la izquierda.
## Así nunca se ve el negro de afuera del mapa ni lo que no es la plaza.
const LIMITES_CAMARA := Rect2i(700, 0, 2052, 1536)
## Paredes del borde del mapa (en scenes/nivel/colisiones.tscn): si Mateo se empuja contra
## una de estas, dice que mejor no se va y se regresa unos pasos.
const BORDES := [
	"CollisionShape2D", "CollisionShape2D2", "CollisionShape2D3", "CollisionShape2D12",
	"CollisionShape2D20", "CollisionShape2D21", "CollisionShape2D29", "CollisionShape2D30",
]
## Cuánto tiempo tiene que empujar contra el borde antes de que salga el mensaje.
const TIEMPO_EMPUJANDO := 0.3
## Cuántos pixeles se regresa Mateo después del mensaje.
const PASOS_ATRAS := 40.0
const MENSAJES_BORDE := [
	"Mejor no me alejo de la plaza... todavía estoy esperando.",
	"No, si me voy ahorita y llega, me la voy a perder. Me quedo por aquí.",
	"Por ahí ya no hay nada que hacer. Mejor me regreso a la plaza.",
]

@onready var _jugador: Jugador = $Jugador
@onready var _paredes: Node = get_node_or_null("Colisiones/Paredes")
var _empujando := 0.0
var _regresando := false
var _mensaje := 0


func _ready() -> void:
	_fijar_camara()
	GameState.etapa_cambio.connect(_al_cambiar_etapa)
	_al_cambiar_etapa(GameState.etapa_prologo)
	if not GameState.llamadas_iniciales_vistas:
		GameState.llamadas_iniciales_vistas = true
		await _reproducir_llamadas_iniciales()
	else:
		HUD.mostrar_marcador(true)


func _al_cambiar_etapa(etapa: int) -> void:
	if etapa == GameState.Etapa.NOCHE:
		Audio.musica("plaza_noche")
	elif etapa == GameState.Etapa.PERSECUCION:
		Audio.musica("tension")
	else:
		Audio.musica("plaza_tarde")


func _reproducir_llamadas_iniciales() -> void:
	HUD.mostrar_marcador(false)
	await get_tree().create_timer(0.4).timeout

	# --- Llamada 1: Valeria ---
	Audio.reproducir("vibracion")
	await get_tree().create_timer(0.5).timeout
	Audio.reproducir("notificacion")

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]El teléfono vibra en sus manos. En la pantalla aparece una llamada entrante de Valeria.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Valeria", "¡Hola, Mateo! Oye, ¿cómo te fue con tu cita? Quería saber si ya ibas de regreso a tu casa...", "res://assets/retratos/valeria_alegre.png", VOZ_VALERIA),
		HUD.linea("Valeria", "...para ver si podía pasar a verte un rato, ya sabes.. muy rara vez nos vemos y-", "res://assets/retratos/valeria_sonrojada.png", VOZ_VALERIA),
		HUD.linea("Mateo", "No... sigo aquí en la Plaza Zaragoza. Todavía estoy esperando.", "res://assets/retratos/mateo_normal.png", VOZ_MATEO),
		HUD.linea("Valeria", "¿Qué? ¿Sigues ahí?! Pero si ya pasó muchísimo tiempo...", "res://assets/retratos/valeria_preocupada.png", VOZ_VALERIA),
		HUD.linea("Valeria", "Oye, ya se está haciendo bastante tarde y dicen que no conviene quedarse solo por esa zona de noche... ¿Seguro que no prefieres irte ya?", "res://assets/retratos/valeria_preocupada.png", VOZ_VALERIA),
		HUD.linea("", "[i][color=#b0b5c4]Mateo apenas le presta atención a la advertencia; el cansancio le pesa más que la precaución, aunque intenta no sonar grosero con ella.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Mateo", "Sí, sí, tranquila... Tampoco es como que tenga algo mejor que hacer ahorita. Podría irme a hacer otra cosa, pero la verdad ni ganas tengo.", "res://assets/retratos/mateo_normal.png", VOZ_MATEO),
		HUD.linea("Valeria", "Bueno, ¡ánimo! A lo mejor nada más se le hizo tarde el camión o... eh... bueno, tampoco es el fin del mundo, ¿no?", "res://assets/retratos/valeria_sonriendo.png", VOZ_VALERIA),
		HUD.linea("", "[i][color=#b0b5c4]Valeria se queda un segundo en silencio, un poco apenada por lo torpe que sonó su intento de animarlo.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Valeria", "Este... ¡ah! Perdón, me están hablando acá en mi casa, tengo que colgar. ¡Cuídate mucho, Mateo, por favor! Bye.", "res://assets/retratos/valeria_incomoda.png", VOZ_VALERIA),
	])


	# --- Llamada 2: Antonio ---
	await get_tree().create_timer(0.6).timeout
	Audio.reproducir("vibracion")
	await get_tree().create_timer(0.5).timeout
	Audio.reproducir("notificacion")

	await HUD.dialogo([
		HUD.linea("", "[i][color=#b0b5c4]Apenas cuelga, el celular vuelve a sonar. Esta vez es Antonio.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Antonio", "¡Qué onda, bro! ¿Cómo andas? ¿Dónde andas metido?", "res://assets/retratos/antonio_alegre.png", VOZ_ANTONIO),
		HUD.linea("Mateo", "Aquí en la Plaza Zaragoza... todavía esperando. Ya sabes, me volvieron a dejar plantado.", "res://assets/retratos/mateo_normal.png", VOZ_MATEO),
		HUD.linea("Antonio", "¡N'hombre, carnal! A este paso de tanto que te dejan plantado te van a salir raíces y te vas a volver un árbol de bellotas gigante ahí en medio de la plaza, jajaja.", "res://assets/retratos/antonio_burlon.png", VOZ_ANTONIO),
		HUD.linea("", "[i][color=#b0b5c4]Mateo suelta una pequeña risa cansada, relajando un poco el gesto.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Mateo", "Jajaja, qué gracioso... Ojalá, al menos así daría sombra. ¿Y tú qué onda, por qué marcas?", "res://assets/retratos/mateo_sonriendo.png", VOZ_MATEO),
		HUD.linea("Antonio", "No, nada, nomás pasaba por aquí cerca y... pues la neta ya se está haciendo bien noche, bro. Si ya te dejaron plantado, mejor ya vete a tu casa, ¿no?", "res://assets/retratos/antonio_normal.png", VOZ_ANTONIO),
		HUD.linea("Antonio", "Además, los camiones ya casi dejan de pasar a esta hora, te vas a quedar varado.", "res://assets/retratos/antonio_serio.png", VOZ_ANTONIO),
		HUD.linea("Mateo", "¿Cómo que ya no pasan? Si apenas va oscureciendo, los camiones pasan hasta después de las diez... ¿Estás seguro que estás bien?", "res://assets/retratos/mateo_confundido.png", VOZ_MATEO),
		HUD.linea("Antonio", "Eh... sí, sí, o sea, digo por el tráfico y eso, hoy vi algo medio raro por el rumbo y mejor prevenir, ¿va? Bueno, ahí te dejo, no te tardes tanto.", "res://assets/retratos/antonio_serio.png", VOZ_ANTONIO),
		HUD.linea("", "[i][color=#b0b5c4]La llamada se corta. Mateo se queda mirando la pantalla extrañado por el tono de su amigo.[/color][/i]", null, VOZ_NARRADOR),
		HUD.linea("Mateo", "Qué raro se puso Antonio... En fin, supongo que no pierdo nada con esperar unos minutitos más antes de irme.", "res://assets/retratos/mateo_normal.png", VOZ_MATEO),
	])
	
	HUD.mostrar_marcador(true)


func _fijar_camara() -> void:
	var camara := _jugador.get_node_or_null("Camera2D") as Camera2D
	if camara == null:
		return
	camara.limit_left = LIMITES_CAMARA.position.x
	camara.limit_top = LIMITES_CAMARA.position.y
	camara.limit_right = LIMITES_CAMARA.end.x
	camara.limit_bottom = LIMITES_CAMARA.end.y
	camara.reset_smoothing()


func _physics_process(delta: float) -> void:
	if _paredes == null or _regresando or not _jugador.puede_moverse or HUD.esta_en_dialogo():
		_empujando = 0.0
		return
	var normal := _choque_con_borde()
	if normal == Vector2.ZERO:
		_empujando = 0.0
		return
	_empujando += delta
	if _empujando >= TIEMPO_EMPUJANDO:
		_empujando = 0.0
		_regresar(normal)


## La normal del choque si en el último movimiento Mateo se topó con una pared del borde.
func _choque_con_borde() -> Vector2:
	# Al empujar contra la pared la velocidad queda en cero, así que se usa lo que presiona.
	var empuje := _jugador._obtener_direccion_input()
	if empuje == Vector2.ZERO:
		return Vector2.ZERO
	for i in _jugador.get_slide_collision_count():
		var choque := _jugador.get_slide_collision(i)
		var forma := choque.get_collider_shape() as Node
		if forma != null and forma.get_parent() == _paredes and String(forma.name) in BORDES and empuje.dot(choque.get_normal()) < 0.0:
			return choque.get_normal()
	return Vector2.ZERO


## Mateo dice que mejor no se va y camina unos pasos de regreso.
func _regresar(normal: Vector2) -> void:
	_regresando = true
	_jugador.puede_moverse = false
	var texto: String = MENSAJES_BORDE[_mensaje % MENSAJES_BORDE.size()]
	_mensaje += 1
	await HUD.dialogo([HUD.linea("Mateo", texto, "res://assets/retratos/mateo_normal.png", VOZ_MATEO)])
	_jugador.puede_moverse = false
	# Camina derecho hacia adentro (en un solo eje, para que use su animación de caminar).
	if absf(normal.x) > absf(normal.y):
		_jugador.caminar_solo = Vector2(signf(normal.x), 0.0)
	else:
		_jugador.caminar_solo = Vector2(0.0, signf(normal.y))
	await get_tree().create_timer(PASOS_ATRAS / _jugador.velocidad).timeout
	_jugador.caminar_solo = Vector2.ZERO
	if not HUD.esta_en_dialogo():
		_jugador.puede_moverse = true
	_regresando = false
