extends CharacterBody3D

# Velocidad del jugador
const WALK_SPEED = 4.0
const SPRINT_SPEED = 7.0
const JUMP_VELOCITY = 4.5
const MAX_HEALTH = 100

var health = MAX_HEALTH
var is_dead = false

# Sensibilidad del mouse
const MOUSE_SENSITIVITY = 0.002

# Referencia a la cabeza del jugador
@onready var head = $Head

# Gravedad del juego
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")


func _ready():
    # Capturar el mouse al iniciar el juego
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func interact():
    var ray = $Head/Camera3D/InteractionRay

    # Actualizar la detección del RayCast
    ray.force_raycast_update()

    print("Se ejecuto la funcion interact()")

    if ray.is_colliding():
        var object = ray.get_collider()

        print("Objeto detectado: ", object.name)

        if object.has_method("interact"):
            object.interact(self)
        else:
            print("El objeto no tiene la funcion interact()")
    else:
        print("El RayCast no detecta ningun objeto")

func _unhandled_input(event):
    # Detectar el movimiento del mouse
    if event is InputEventMouseMotion:
        head.rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
        $Head/Camera3D.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)

        # Evitar que la cámara gire demasiado hacia arriba o abajo
        $Head/Camera3D.rotation.x = clamp(
            $Head/Camera3D.rotation.x,
            deg_to_rad(-80),
            deg_to_rad(80)
        )

    # Liberar el mouse al presionar Escape
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(_delta):
    if Input.is_action_just_pressed("interact"):
        print("Se detecto la tecla E")
        interact()

func _physics_process(delta):
    # Aplicar gravedad cuando el jugador está en el aire
    if not is_on_floor():
        velocity.y -= gravity * delta

    # Saltar
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = JUMP_VELOCITY

    # Determinar si el jugador está corriendo
    var speed = WALK_SPEED

    if Input.is_action_pressed("sprint"):
        speed = SPRINT_SPEED

    # Obtener la dirección del movimiento
    var input_direction = Input.get_vector(
        "move_left",
        "move_right",
        "move_forward",
        "move_backward"
    )

    # Convertir la dirección según la orientación del jugador
    var direction = (head.global_transform.basis * Vector3(
        input_direction.x, 0, input_direction.y
    )).normalized()

    # Mover al jugador
    if direction:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
    else:
        velocity.x = move_toward(velocity.x, 0, speed)
        velocity.z = move_toward(velocity.z, 0, speed)


    # Ejecutar el movimiento y las colisiones
    move_and_slide()
func take_damage(damage: int):
        if is_dead:
            return

        health -= damage

        print("El jugador recibio ", damage, " de dano.")
        print("Vida del jugador: ", health, "/", MAX_HEALTH)

        if health <= 0:
            die()


func heal(amount: int) -> int:
    if is_dead:
        return 0

    var previous_health = health

    health = min(health + amount, MAX_HEALTH)

    var healed_amount = health - previous_health

    if healed_amount > 0:
        print("El jugador recupero ", healed_amount, " puntos de vida.")
        print("Vida actual: ", health, "/", MAX_HEALTH)

    return healed_amount


func die():
    is_dead = true

    print("¡HAS MUERTO! GAME OVER")

    set_physics_process(false)
    set_process_input(false)
    set_process_unhandled_input(false)

    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

    await get_tree().create_timer(2.0).timeout

    get_tree().reload_current_scene()
