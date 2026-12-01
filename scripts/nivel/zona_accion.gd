class_name ZonaAccion
extends Interactuable
## Zona de "[E] ..." que llama a una función del nivel en lugar de a un interactuar()
## del padre (#77). Así un mismo script de nivel maneja varios objetos.
##
##   var zona := ZonaAccion.new()
##   zona.texto = "Revisar el archivero C"
##   zona.accion = _usar_archivero
##   $Objetos/ArchiveroC.add_child(zona)

## Función que se llama (y se espera) al presionar E.
var accion: Callable


func interactuar() -> void:
	interactuado.emit()
	if accion.is_valid():
		await accion.call()
