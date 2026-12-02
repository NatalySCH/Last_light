extends CharacterBody3D

const SPEED = 2.5
const GRAVITY = 9.8
const ATTACK_RANGE = 1.5
const ATTACK_DAMAGE = 10
const ATTACK_COOLDOWN = 1.0

var health = 100
var player = null
var attack_timer = 0.0

func _ready():
    # Busca al jugador por el grupo "player"
    player = get_tree().get_first_node_in_group("player")
    add_to_group("zombies")

func _physics_process(delta):
    # Gravedad
    if not is_on_floor():
        velocity.y -= GRAVITY * delta

    if player:
        # Vector hacia el jugador, ignorando la altura
        var direction = player.global_position - global_position
        direction.y = 0
        var distance = direction.length()

        if distance > ATTACK_RANGE:
            # Perseguir
            direction = direction.normalized()
            velocity.x = direction.x * SPEED
            velocity.z = direction.z * SPEED
            look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z))
        else:
            # Detenerse y atacar
            velocity.x = 0
            velocity.z = 0
            attack_timer -= delta
            if attack_timer <= 0:
                attack_timer = ATTACK_COOLDOWN
                if player.has_method("take_damage"):
                    player.take_damage(ATTACK_DAMAGE)

    move_and_slide()

func take_damage(damage):
    health -= damage
    print("Zombi recibe daño. Vida: ", health)
    if health <= 0:
        die()

func die():
    queue_free()