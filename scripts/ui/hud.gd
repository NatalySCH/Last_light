extends CanvasLayer

@onready var health_bar = $Interface/HealthBar
@onready var health_text = $Interface/HealthText
@onready var ammo_text = $Interface/AmmoText

var player = null
var weapon = null


func _ready():
    await get_tree().process_frame

    player = get_tree().get_first_node_in_group("player")
    weapon = get_tree().get_first_node_in_group("weapon")


func _process(_delta):
    if is_instance_valid(player):
        update_health()

    if is_instance_valid(weapon):
        update_ammo()


func update_health():
    health_bar.value = player.health

    health_text.text = "VIDA: " + str(player.health) + " / 100"


func update_ammo():
    ammo_text.text = "MUNICION: " + str(weapon.current_ammo) + " / " + str(weapon.reserve_ammo)
