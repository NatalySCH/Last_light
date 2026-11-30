extends Node3D

@onready var shoot_ray: RayCast3D = $ShootRay

const MAX_AMMO = 12

var current_ammo = MAX_AMMO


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
        print("Impacto: ", target.name)

        if target.has_method("take_damage"):
            target.take_damage(25)
    else:
        print("Disparo sin impacto")

    print("Municion: ", current_ammo, "/", MAX_AMMO)


func reload_weapon():
    current_ammo = MAX_AMMO
    print("Arma recargada")
    print("Municion: ", current_ammo, "/", MAX_AMMO)
