extends StaticBody3D

# Cantidad de vida que recupera el botiquin
@export var heal_amount: int = 40


func interact(player):
	# Comprobar que el jugador tenga el metodo heal()
	if not player.has_method("heal"):
		print("El jugador no tiene la funcion heal().")
		return

	# Curar al jugador
	var healed_amount = player.heal(heal_amount)

	# Eliminar el botiquin solamente si se recupero vida
	if healed_amount > 0:
		print("Botiquin recogido.")
		queue_free()
	else:
		print("No puedes recoger el botiquin: tu vida esta completa o no puedes curarte.")
