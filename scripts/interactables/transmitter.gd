extends StaticBody3D

# Indica si el transmisor ya fue reparado.
var repaired := false


func interact(_player):
    # Evitar reparar el transmisor varias veces.
    if repaired:
        print("El transmisor ya está reparado.")
        return

    # Obtener la escena principal.
    var main = get_tree().current_scene

    # Buscar el administrador de misiones.
    var mission_manager = main.get_node_or_null("MissionManager")

    if mission_manager == null:
        print("No se encontro MissionManager.")
        return

    # Comprobar si se tienen los tres componentes.
    if not mission_manager.has_all_components():
        print("Te faltan componentes para reparar el transmisor.")
        return

    # Registrar la reparacion en el controlador principal.
    if main.mark_transmitter_repaired():
        repaired = true
        print("¡Transmisor reparado correctamente!")
        print("La señal de rescate está lista para enviarse.")
    else:
        print("No puedes reparar el transmisor en este momento.")
