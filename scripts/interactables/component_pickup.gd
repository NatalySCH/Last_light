extends StaticBody3D

# Identificador del componente que representa este objeto.
@export_enum("circuit_board", "battery", "antenna")
var component_id: String = "circuit_board"


func interact(_player):
	# Buscar el administrador de misiones.
	var mission_manager = get_tree().current_scene.get_node_or_null("MissionManager")

	if mission_manager == null:
		print("No se encontro MissionManager.")
		return

	# Registrar el componente recogido.
	if mission_manager.collect_component(component_id):
		print("Componente recogido correctamente: ", component_id)
		queue_free()
	else:
		print("No se pudo recoger el componente.")
