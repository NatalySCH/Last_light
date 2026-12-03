extends Node

# Se emite cuando se recoge un componente.
signal component_collected(component_id: String, total_collected: int)


# Componentes necesarios para reparar el transmisor.
var required_components := {
    "circuit_board": false,
    "battery": false,
    "antenna": false
}


# Registra un componente recogido por el jugador.
func collect_component(component_id: String) -> bool:
    # Comprobar que el componente exista.
    if not required_components.has(component_id):
        push_warning("Componente desconocido: " + component_id)
        return false

    # Evitar recoger el mismo componente dos veces.
    if required_components[component_id]:
        print("Ya tienes este componente: ", component_id)
        return false

    # Registrar el componente.
    required_components[component_id] = true

    print("Componente recogido: ", component_id)

    # Notificar que se recogio un componente.
    component_collected.emit(component_id, get_collected_count())

    return true


# Devuelve la cantidad de componentes recogidos.
func get_collected_count() -> int:
    var total := 0

    for collected in required_components.values():
        if collected:
            total += 1

    return total


# Comprueba si se consiguieron todos los componentes.
func has_all_components() -> bool:
    for collected in required_components.values():
        if not collected:
            return false

    return true
