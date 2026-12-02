extends DirectionalLight3D

signal phase_changed(is_day: bool)
signal night_survived(night: int)

@export_range(1, 3) var first_night := 1
var completed := false

# Duracion de cada fase en segundos
@export var DAY_DURATION = 300.0
@export var NIGHT_DURATION = 180.0

# Cantidad de noches del nivel
@export var TOTAL_NIGHTS = 2

# Referencia al ambiente del escenario
@export var world_environment: WorldEnvironment

# Variables del ciclo
var is_day = true
var current_night = 0
var phase_timer = 0.0

# Variables para la transicion de iluminacion
const TRANSITION_DURATION = 8.0

var transition_timer = TRANSITION_DURATION

var start_energy = 1.0
var target_energy = 1.0

var start_rotation = -45.0
var target_rotation = -45.0

var start_ambient = 1.0
var target_ambient = 1.0

var start_background = 1.0
var target_background = 1.0


func _ready():
    light_energy = 1.0
    rotation_degrees.x = -45.0

    if world_environment != null:
        if world_environment.environment != null:
            world_environment.environment.ambient_light_energy = 1.0
            world_environment.environment.background_energy_multiplier = 1.0


func _process(delta):
    # Contar el tiempo de la fase actual
    if completed:
        update_lighting(delta)
        return
    phase_timer += delta

    # Realizar transicion de iluminacion
    update_lighting(delta)

    # Comprobar si termino la fase
    var duration = DAY_DURATION if is_day else NIGHT_DURATION

    if phase_timer >= duration:
        phase_timer = 0.0
        change_phase()


func global_night() -> int:
    return first_night + maxi(current_night - 1, 0)


func change_phase() -> void:
    if completed:
        return
    phase_timer = 0.0
    if is_day:
        is_day = false
        current_night += 1
        set_lighting(0.08, 10.0, 0.15, 0.2)
        phase_changed.emit(false)
        return

    is_day = true
    completed = current_night >= TOTAL_NIGHTS
    set_lighting(1.0, -45.0, 1.0, 1.0)
    phase_changed.emit(true)
    night_survived.emit(global_night())


func set_lighting(energy, rotation, ambient, background):
    start_energy = light_energy
    target_energy = energy

    start_rotation = rotation_degrees.x
    target_rotation = rotation

    if world_environment != null:
        if world_environment.environment != null:
            start_ambient = world_environment.environment.ambient_light_energy
            target_ambient = ambient

            start_background = world_environment.environment.background_energy_multiplier
            target_background = background

    transition_timer = 0.0


func update_lighting(delta):
    if transition_timer >= TRANSITION_DURATION:
        return

    transition_timer += delta

    var progress = clamp(
        transition_timer / TRANSITION_DURATION,
        0.0,
        1.0
    )

    light_energy = lerp(start_energy, target_energy, progress)

    rotation_degrees.x = lerp(
        start_rotation,
        target_rotation,
        progress
    )

    if world_environment != null:
        if world_environment.environment != null:
            world_environment.environment.ambient_light_energy = lerp(
                start_ambient,
                target_ambient,
                progress
            )

            world_environment.environment.background_energy_multiplier = lerp(
                start_background,
                target_background,
                progress
            )
