class_name Jugador
extends Personaje
## Mateo: lee las acciones del Input Map y se mueve en 4 direcciones.

## Cuadro de la animación del hachazo en el que el hacha pega.
const CUADRO_DEL_GOLPE: int = 3

## En false el jugador no se mueve (por ejemplo, mientras hay un diálogo abierto).
var puede_moverse: bool = true
## Mientras no puede moverse, camina solo en esta dirección (por ejemplo, para regresarse
## de la orilla de la plaza). En Vector2.ZERO se queda quieto.
var caminar_solo: Vector2 = Vector2.ZERO
## En true camina con el hacha en la mano y puede usar golpear_con_hacha() (#86).
var con_hacha: bool = false:
	set(valor):
		con_hacha = valor
		prefijo_animacion = "hacha_" if valor else ""

var _golpeando: bool = false


func _ready() -> void:
	super._ready()
	HUD.bloqueo_cambio.connect(_al_cambiar_bloqueo)
	animacion.frame_changed.connect(_al_cambiar_cuadro)
	var reaparicion: Variant = GameState.tomar_posicion_pendiente()
	if reaparicion != null:
		global_position = reaparicion


func _physics_process(_delta: float) -> void:
	if _golpeando:
		return
	var direccion: Vector2 = Vector2.ZERO
	if puede_moverse:
		direccion = _obtener_direccion_input()
	elif caminar_solo != Vector2.ZERO:
		direccion = caminar_solo
	mover(direccion)


## Activa o desactiva el modo huida de la persecución: con Shift Mateo corre (issue #8).
func activar_modo_huida(activo: bool) -> void:
	($Acciones as AccionesJugador).activar_modo_huida(activo)


## Da un hachazo hacia donde mira y llama a `al_pegar` cuando el hacha llega al frente.
## Usar con await: termina al acabar la animación.
func golpear_con_hacha(al_pegar: Callable) -> void:
	_golpeando = true
	velocity = Vector2.ZERO
	animacion.play("hacha_golpe_" + ultima_direccion)
	while animacion.is_playing() and animacion.frame < CUADRO_DEL_GOLPE:
		await animacion.frame_changed
	al_pegar.call()
	if animacion.is_playing():
		await animacion.animation_finished
	_golpeando = false
	actualizar_animacion(Vector2.ZERO)


func _al_cambiar_bloqueo(bloqueado: bool) -> void:
	puede_moverse = not bloqueado


## Un paso en los cuadros 0 y 2 de la animación de caminar.
func _al_cambiar_cuadro() -> void:
	if animacion.animation.contains("walk_") and animacion.frame % 2 == 0:
		Audio.reproducir("paso", -4.0, randf_range(0.85, 1.15))


## Lee las acciones de movimiento y regresa una sola dirección (sin diagonales).
func _obtener_direccion_input() -> Vector2:
	var dir_x: float = Input.get_axis("mover_izquierda", "mover_derecha")
	var dir_y: float = Input.get_axis("mover_arriba", "mover_abajo")
	if dir_x != 0.0:
		return Vector2(signf(dir_x), 0.0)
	if dir_y != 0.0:
		return Vector2(0.0, signf(dir_y))
	return Vector2.ZERO
