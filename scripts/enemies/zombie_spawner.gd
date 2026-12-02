extends Node3D

@export var zombie_scene: PackedScene
@export var day_night: DirectionalLight3D

@export var spawn_interval = 8.0
@export var initial_max_zombies = 4
@export var extra_zombies_per_night = 2

@onready var spawn_points = [
    $SpawnPoint1,
    $SpawnPoint2,
    $SpawnPoint3,
    $SpawnPoint4
]

var spawn_timer = 0.0
var last_night = 0
var spawned_this_night = 0


func _ready():
    randomize()


func _process(delta):
    if day_night == null or zombie_scene == null:
        return

    # No generar zombis durante el dia
    if day_night.is_day:
        spawn_timer = 0.0
        return

    # Detectar el comienzo de una nueva noche
    if last_night != day_night.current_night:
        last_night = day_night.current_night
        spawned_this_night = 0

    # Aumentar la cantidad de enemigos cada noche
    var max_spawns = 4 + (day_night.current_night - 1) * 3

    if spawned_this_night >= max_spawns:
        return

    # Limitar zombis simultaneos
    var active_zombies = get_tree().get_nodes_in_group("zombies")

    var current_max_zombies = initial_max_zombies + (
    (day_night.current_night - 1) * extra_zombies_per_night)

    if active_zombies.size() >= current_max_zombies:
        return

    spawn_timer += delta

    if spawn_timer >= spawn_interval:
        spawn_timer = 0.0
        spawn_zombie()


func spawn_zombie():
    var point = spawn_points[randi() % spawn_points.size()]

    var zombie = zombie_scene.instantiate()

    add_child(zombie)

    zombie.global_position = point.global_position

    spawned_this_night += 1

    print("Zombie generado. Noche: ", last_night)
