extends Node3D

@onready var shoot_ray: RayCast3D = $ShootRay

const MAX_AMMO = 12
const MAX_RESERVE_AMMO = 60

var current_ammo = MAX_AMMO
var reserve_ammo = 36


func _unhandled_input(event):
    if event.is_action_pressed("shoot"):
        shoot()

    if event.is_action_pressed("reload"):
        reload_weapon()


func shoot():
    if current_ammo <= 0:
        print("Sin municion. Recarga el arma.")
        return

    current_ammo -= 1

    shoot_ray.force_raycast_update()

    if shoot_ray.is_colliding():
        var target = shoot_ray.get_collider()

        if target.has_method("take_damage"):
            target.take_damage(25)

    print("Municion: ", current_ammo, "/", MAX_AMMO)


func reload_weapon():
    if current_ammo == MAX_AMMO:
        print("El cargador ya esta lleno.")
        return

    if reserve_ammo <= 0:
        print("No tienes municion de reserva.")
        return

    var needed_ammo = MAX_AMMO - current_ammo
    var ammo_to_reload = min(needed_ammo, reserve_ammo)

    current_ammo += ammo_to_reload
    reserve_ammo -= ammo_to_reload

    print("Arma recargada.")
    print("Municion: ", current_ammo, "/", MAX_AMMO)
    print("Reserva: ", reserve_ammo)


func add_ammo(amount: int) -> int:
    var previous_reserve = reserve_ammo

    reserve_ammo = min(
        reserve_ammo + amount,
        MAX_RESERVE_AMMO
    )

    var ammo_added = reserve_ammo - previous_reserve

    if ammo_added > 0:
        print("Municion recogida: ", ammo_added)
        print("Reserva actual: ", reserve_ammo)
    else:
        print("La reserva de municion esta llena.")

    return ammo_added
