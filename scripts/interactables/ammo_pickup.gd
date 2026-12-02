extends StaticBody3D

# Cantidad de municion que contiene la caja
@export var ammo_amount: int = 12


func interact(player):
    # Buscar el arma del jugador
    var weapon = player.get_node_or_null("Head/Camera3D/Weapon")

    if weapon == null:
        print("No se encontro el arma del jugador.")
        return

    # Comprobar que el arma pueda recibir municion
    if not weapon.has_method("add_ammo"):
        print("El arma no tiene la funcion add_ammo().")
        return

    # Agregar municion al arma
    var ammo_added = weapon.add_ammo(ammo_amount)

    # Eliminar la caja solamente si se recogio municion
    if ammo_added > 0:
        print("Caja de municion recogida.")
        queue_free()
    else:
        print("No puedes recoger mas municion.")