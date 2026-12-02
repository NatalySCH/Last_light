# Conectar la zona industrial

El bosque es el nivel jugable desde la escena principal. Completar sus dos noches concede las recompensas y deja el refugio disponible para explorar si todavía no hay un nivel industrial asignado.

1. En el nodo raíz de `scenes/main.tscn`, asigna la escena industrial a la propiedad **Industrial Level**.
2. En la raíz de la escena industrial, añade un `Marker3D` llamado `PlayerSpawn` y una luz llamada `DirectionalLight3D` con `scripts/systems/day_night.gd`. Conserva 300 segundos de día, 180 de noche y dos noches. La escena principal numerará sus noches a partir de la 3. Para usar el spawner existente, asígnale esa luz y cuatro marcadores con los nombres `SpawnPoint1` a `SpawnPoint4`.
3. Cuando termine la reparación del transmisor industrial, llama a `get_tree().current_scene.mark_transmitter_repaired()`. La noche 4 resolverá el estado de la misión con ese dato. En el bosque, `ForestLevel/ForestLandmarks/ShelterRelay/TransmitterLink` identifica la repetidora y `ForestLevel/Shelter/CommunicationsRadio` identifica la radio interior. La repetidora es un punto de integración para el equipo.

La transición reutiliza el jugador y su arma, incluida la reserva, los cargadores, la selección de arma y las recompensas. **Q** cambia de bláster tras la noche 2. Tras la noche 3, **G** alterna el modo lanzagranadas y el disparo consume una carga.
