# Verifica a travessia de saída e a sequência de vitória.
extends Node

const Game = preload("res://scenes/world/labyrinth/labirinto.tscn")
var failures: Array[String] = []

# Registra falhas sem interromper a validação da outra saída.
func check(condition: bool, message: String) -> void:
    if not condition:
        failures.append(message)
        printerr(message)

# Pressiona E fora do eixo e verifica que a travessia completa dispensa outras teclas.
func test_exit(room_id: String, lateral_offset: Vector2) -> void:
    var game: Node = Game.instantiate()
    game.set("random_spawn", false)
    get_tree().root.add_child(game)
    await get_tree().physics_frame
    game.call("load_room", room_id)
    await get_tree().physics_frame
    var marker: Marker2D = game.get("room").get_node("Saida/Interacao")
    game.get("player").global_position = marker.global_position + lateral_offset
    var initial_position: Vector2 = game.get("player").global_position
    var camera: Camera2D = game.get("camera")
    var camera_offset := camera.offset
    var music := get_node("/root/EstadoJogo/MenuMusic") as AudioStreamPlayer
    check(not music.playing, "%s começou com trilha na exploração." % room_id)
    game.set("score", 1000)
    game.set("lives", 2)
    var sequence: CanvasLayer = game.get_node("SequenciaVitoria")
    sequence.set("black_hold_duration", 0.03)
    var event := InputEventAction.new()
    event.action = &"interact"
    event.pressed = true
    game.call("_unhandled_input", event)
    check(game.get("victory_traversal_active"), "%s não iniciou abertura da saída ao pressionar E." % room_id)
    check(not game.get("finished") and not sequence.visible, "%s iniciou a finalização antes de abrir e atravessar." % room_id)
    check(not game.get("player").controls_enabled, "%s permitiu movimento durante a abertura." % room_id)
    check(game.get("score") == 1000, "%s pontuou antes da travessia." % room_id)
    # A placa inteira recolhe no início, sem encobrir o vão com o fundo.
    check(not game.room.get_node("Saida/Placa").visible, "Placa permaneceu sobre a saída.")
    if room_id == "S14":
        check(not game.room.get_node("Passagens/Porta_Oeste/BatenteSuperior").visible, "Batente comum cobre o ouro.")
    var door: Area2D = game.get("victory_exit_door")
    var open_wait := 0
    while not door.opened and open_wait < 90:
        await get_tree().physics_frame
        open_wait += 1
    check(door.opened and not door.opening, "%s não terminou de abrir a porta." % room_id)
    check(not game.get("player").controls_enabled, "%s liberou os controles no meio da travessia." % room_id)
    check(not sequence.visible and not game.get("finished"), "%s iniciou o apagão antes de atravessar." % room_id)
    var passage: Marker2D = game.get("room").get_node("Saida/Passagem")
    var move_wait := 0
    while not game.get("victory_crossed") and move_wait < 180:
        await get_tree().physics_frame
        move_wait += 1
    await get_tree().physics_frame
    var blockers: Array[String] = []
    for collision_index in game.get("player").get_slide_collision_count():
        blockers.append(str(game.get("player").get_slide_collision(collision_index).get_collider().get_path()))
    check(game.get("victory_crossed"), "%s personagem não atravessou o vão (posição %s; alvo %s; colisores %s)." % [room_id, game.get("player").global_position, passage.global_position, blockers])
    check(game.get("player").global_position != initial_position, "%s personagem não caminhou pela passagem." % room_id)
    check(game.get("player").global_position.is_equal_approx(passage.global_position), "%s não alinhou com a passagem." % room_id)
    check(not game.get("player").get_node("AnimatedSprite2D").visible, "%s mostrou o personagem depois da saída." % room_id)
    check(game.get("finished") and game.get("escaped"), "%s não concluiu a partida após cruzar." % room_id)
    check(not game.get("player").controls_enabled, "%s manteve controles durante a dissolução." % room_id)
    check(game.get("score") == 1700, "%s não preservou o bônus final exatamente uma vez." % room_id)
    check(sequence.visible, "%s não iniciou dissolução após atravessar." % room_id)
    # Confere o início e a sincronização do som com a animação.
    var collapse := sequence.get_node("Desabamento") as AudioStreamPlayer
    check(collapse.playing, "%s não iniciou o desabamento." % room_id)
    check(is_equal_approx(collapse.stream.get_length(), 3.8), "%s manteve a duração anterior do áudio." % room_id)
    check(is_equal_approx(collapse.stream.get_length() / collapse.pitch_scale, sequence.get("dissolve_duration")), "%s dessincronizou o desabamento." % room_id)
    check(not music.playing, "%s tocou trilha na travessia." % room_id)
    # Aguarda o tremor ganhar intensidade antes de verificar o deslocamento da câmera.
    await get_tree().create_timer(0.32).timeout
    check(not camera.offset.is_equal_approx(camera_offset), "%s não tremeu a câmera." % room_id)
    event = InputEventAction.new()
    event.action = &"interact"
    event.pressed = true
    game.call("_unhandled_input", event)
    game.call("_finish_run", true)
    check(game.get("score") == 1700, "%s contou o bônus mais de uma vez." % room_id)
    await sequence.completed
    await get_tree().process_frame
    check(sequence.visible, "%s não manteve o apagão final visível." % room_id)
    check(camera.offset.is_equal_approx(camera_offset), "%s manteve a câmera deslocada." % room_id)
    check(not music.playing, "%s tocou trilha na história da fuga." % room_id)
    # O jogador conclui a narrativa antes de acessar o resultado.
    var story = game.get_node("Historia/Fuga")
    check(story.visible and not game.get_node("Resultado").visible, "Ordem incorreta entre fuga e resultado.")
    # O vento volta depois do apagão, sem religar o player de música.
    await get_tree().create_timer(0.6).timeout
    var wind := game.get_node("VentoCaverna") as AudioStreamPlayer
    check(wind.playing and wind.volume_linear > 0.0, "%s deixou a fuga sem vento." % room_id)
    story.get_node("Acoes/Pular").pressed.emit()
    check(game.get_node("Resultado").visible, "%s não mostrou o resultado final." % room_id)
    check(game.get_node("Resultado/Overlay/Centro/Moldura/Conteudo/Titulo").text == "Você escapou!", "%s não mostrou a mensagem de vitória." % room_id)
    check(game.get_node("Resultado/Overlay/Centro/Moldura/Conteudo/Inscricao").text.contains("1700"), "%s perdeu a pontuação final." % room_id)
    # O desmanche consome as células reais da instância desta partida.
    for camada: TileMapLayer in game.room.find_children("*", "TileMapLayer", true, false):
        check(camada.get_used_cells().is_empty(), "Restaram tiles em " + camada.name)
    # Verifica a cor persistida e que o desabamento termina antes do desfecho.
    var veil := sequence.get_node("VeloPreto") as ColorRect
    var dissolve: ShaderMaterial = veil.material
    check(veil.color == Color.BLACK, "%s manteve o clarão no lugar do apagão." % room_id)
    check(not collapse.playing, "%s manteve o desabamento após a transição." % room_id)
    check(is_equal_approx(dissolve.get_shader_parameter("progress"), 1.0), "%s não concluiu o desmanche em preto." % room_id)
    check(game.get_node("Resultado/Overlay/Centro/Moldura/Conteudo/Acoes/Reiniciar").pressed.get_connections().size() > 0, "Botão de reinício desconectado.")
    check(game.get_node("Resultado/Overlay/Centro/Moldura/Conteudo/Acoes/Menu").pressed.get_connections().size() > 0, "Botão de menu desconectado.")
    game.free()
    await get_tree().physics_frame

# Executa a sequência completa pelas duas saídas externas.
func _ready() -> void:
    call_deferred("_run")

# Executa as verificações deste cenário.
func _run() -> void:
    await test_exit("S14", Vector2(24, 30))
    await test_exit("S21", Vector2(-27, 31))
    print("SEQUENCIA_VITORIA_RESULT ", failures)
    get_tree().quit(0 if failures.is_empty() else 1)
