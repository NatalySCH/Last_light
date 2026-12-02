extends CanvasLayer

@onready var health_bar: ProgressBar = $Interface/HealthBar
@onready var health_text: Label = $Interface/HealthText
@onready var ammo_text: Label = $Interface/AmmoText
@onready var phase_text: Label = $Interface/PhaseText
@onready var notice: Label = $Interface/Notice

var player: Node
var weapon: Node
var cycle: Node
var _notice_time := 0.0


func _ready() -> void:
    await get_tree().process_frame
    player = get_tree().get_first_node_in_group("player")
    weapon = get_tree().get_first_node_in_group("weapon")


func _process(delta: float) -> void:
    if is_instance_valid(player):
        update_health()
    if is_instance_valid(weapon):
        update_ammo()
    if is_instance_valid(cycle):
        if cycle.completed:
            phase_text.text = "Nivel superado"
        else:
            var upcoming_night: int = cycle.first_night + cycle.current_night
            phase_text.text = "Día · Noche %d próxima" % upcoming_night if cycle.is_day else "Noche %d" % cycle.global_night()
    if _notice_time > 0.0:
        _notice_time -= delta
        if _notice_time <= 0.0:
            notice.hide()


func update_health() -> void:
    health_bar.value = player.health
    health_text.text = "VIDA: %d / 100" % player.health


func update_ammo() -> void:
    var text := "%s · %d / %d  |  Reserva %d" % [weapon.weapon_name(), weapon.current_ammo, weapon.MAX_AMMO, weapon.reserve_ammo]
    if weapon.second_blaster_unlocked:
        text += "\n[Q] Cambiar bláster"
    if weapon.launcher_unlocked:
        var mode := "Lanzagranadas" if weapon.grenade_mode else "Disparo"
        text += "\n[G] %s · Cargas %d" % [mode, weapon.grenade_charges]
    ammo_text.text = text


func show_notice(text: String, seconds := 5.0) -> void:
    notice.text = text
    _notice_time = seconds
    notice.show()
