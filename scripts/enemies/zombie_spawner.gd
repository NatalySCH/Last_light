extends Node3D

@export var zombie_scene: PackedScene
@export var day_night: DirectionalLight3D

const INTERVALS := [24.0, 16.0, 11.0, 8.0]
const NIGHT_BUDGETS := [6, 10, 15, 21]
const ACTIVE_LIMITS := [3, 5, 7, 9]

@onready var spawn_points := [$SpawnPoint1, $SpawnPoint2, $SpawnPoint3, $SpawnPoint4]

var spawn_timer := 0.0
var last_night := 0
var spawned_this_night := 0
var _next_point := 0


func _ready() -> void:
    _next_point = randi_range(0, spawn_points.size() - 1)
    if day_night:
        day_night.phase_changed.connect(_on_phase_changed)


func _process(delta: float) -> void:
    if day_night == null or zombie_scene == null or day_night.is_day:
        return
    var night: int = day_night.global_night()
    var index := clampi(night - 1, 0, NIGHT_BUDGETS.size() - 1)
    if last_night != night:
        last_night = night
        spawned_this_night = 0
        spawn_timer = 0.0
    if spawned_this_night >= NIGHT_BUDGETS[index]:
        return
    spawn_timer = minf(spawn_timer + delta, INTERVALS[index])
    if spawn_timer < INTERVALS[index]:
        return
    if get_tree().get_node_count_in_group("zombies") >= ACTIVE_LIMITS[index]:
        return
    spawn_timer = 0.0
    spawn_zombie()


func spawn_zombie() -> void:
    var point: Marker3D = spawn_points[_next_point]
    _next_point = (_next_point + 1) % spawn_points.size()
    var zombie := zombie_scene.instantiate() as Node3D
    add_child(zombie)
    zombie.global_position = point.global_position
    spawned_this_night += 1


func _on_phase_changed(day: bool) -> void:
    if not day:
        return
    for child in get_children():
        if child.is_in_group("zombies"):
            child.queue_free()
