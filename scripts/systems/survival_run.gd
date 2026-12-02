extends Node3D

@export var industrial_level: PackedScene

@onready var player = $Player
@onready var hud = $HUD
@onready var weapon = $Player/Head/Camera3D/Weapon
@onready var level: Node3D = $ForestLevel

var _awarded_through := 0
var _transmitter_repaired := false
var _industrial := false


func _ready() -> void:
    _bind_cycle(1)


func _bind_cycle(first_night: int) -> void:
    var cycle = level.get_node("DirectionalLight3D")
    cycle.first_night = first_night
    cycle.night_survived.connect(_on_night_survived)
    hud.cycle = cycle


func _on_night_survived(night: int) -> void:
    if player.is_dead or night != _awarded_through + 1 or night > 4 or (night >= 3 and not _industrial):
        return
    _awarded_through = night
    match night:
        1:
            var added: int = weapon.add_ammo(24)
            hud.show_notice("Noche 1 superada · +%d de reserva" % added)
        2:
            weapon.second_blaster_unlocked = true
            if industrial_level:
                hud.show_notice("Noche 2 superada · Bláster B desbloqueado [Q]", 7.0)
                _enter_industrial.call_deferred()
            else:
                hud.show_notice("Bosque completado · Bláster B desbloqueado [Q]\nZona industrial pendiente", 0.0)
        3:
            weapon.launcher_unlocked = true
            weapon.grenade_charges += 1
            hud.show_notice("Noche 3 superada · Una carga de lanzagranadas [G]")
        4:
            if _transmitter_repaired:
                hud.show_notice("Misión cumplida · Transmisor reparado y señal enviada", 0.0)
            else:
                hud.show_notice("Sobreviviste las cuatro noches · Transmisor sin reparar", 0.0)


func _enter_industrial() -> void:
    var destination := industrial_level.instantiate() as Node3D
    var spawn := destination.get_node_or_null("PlayerSpawn") as Marker3D
    var cycle := destination.get_node_or_null("DirectionalLight3D")
    if not spawn or not cycle or not cycle.has_signal("night_survived"):
        destination.free()
        hud.show_notice("Zona industrial pendiente de configuración", 0.0)
        return
    remove_child(level)
    level.queue_free()
    level = destination
    _industrial = true
    add_child(level)
    _bind_cycle(3)
    player.global_position = spawn.global_position
    player.head.global_rotation.y = spawn.global_rotation.y
    player.get_node("Head/Camera3D").rotation.x = 0.0
    player.velocity = Vector3.ZERO


func mark_transmitter_repaired() -> bool:
    # El transmisor solo se puede reparar en la zona industrial.
    if not _industrial:
        return false

    # No permitir reparaciones después de completar la cuarta noche.
    if _awarded_through >= 4:
        return false

    _transmitter_repaired = true
    return true
