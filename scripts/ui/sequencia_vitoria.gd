# Executa a sequência visual de vitória e saída do labirinto.
extends CanvasLayer

signal completed

## Duração do desmanche e intensidade editável do tremor.
@export_range(0.5, 6.0, 0.1) var dissolve_duration := 3.8
@export_range(0.0, 16.0, 0.5) var shake_strength := 8.0
## Mantém o apagão após a sala e o som terminarem.
@export_range(0.0, 2.0, 0.05) var black_hold_duration := 0.65

@onready var black_veil: ColorRect = $VeloPreto
@onready var collapse: AudioStreamPlayer = $Desabamento
var playing := false

# Dissolve o mundo depois que o personagem já atravessou a saída.
func play(sala: Node2D, arco: Node2D, camera: Camera2D) -> void:
	if playing:
		return
	playing = true
	show()
	black_veil.modulate.a = 1.0
	black_veil.material.set_shader_parameter("progress", 0.0)
	# Agrupa as células por distância ao arco para consumir primeiro os tiles mais distantes.
	var origem := arco.global_position if arco != null else sala.global_position
	var faixas: Array[Array] = []
	var largura := 24.0
	for camada: TileMapLayer in sala.find_children("*", "TileMapLayer", true, false):
		for celula in camada.get_used_cells():
			var centro := camada.to_global(camada.map_to_local(celula))
			var indice := floori(centro.distance_to(origem) / largura)
			while faixas.size() <= indice:
				faixas.append([])
			faixas[indice].append([camada, celula])
	var total := faixas.size()
	var dissolve_tween := create_tween()
	# Ajusta a velocidade para que o som acompanhe a duração editável da animação.
	if collapse.stream != null and collapse.stream.get_length() > 0.0:
		collapse.pitch_scale = collapse.stream.get_length() / dissolve_duration
		collapse.play()
	# O tremor aumenta no desmanche e cede à medida que o apagão fecha.
	var camera_offset := camera.offset
	var tremor := create_tween()
	tremor.tween_method(_shake.bind(camera, camera_offset), 0.0, dissolve_duration, dissolve_duration)
	# Consome a sala antes de o apagão preencher a tela.
	dissolve_tween.tween_method(func(fracao: float):
		while faixas.size() > roundi(total * (1.0 - fracao)):
			for tile in faixas.pop_back():
				tile[0].erase_cell(tile[1])
	, 0.0, 1.0, dissolve_duration * 0.60)
	dissolve_tween.parallel().tween_property(sala, "modulate:a", 0.0, dissolve_duration * 0.30).set_delay(dissolve_duration * 0.30)
	dissolve_tween.tween_callback(func():
		var tela := black_veil.get_viewport_transform() * Vector2.ZERO
		if arco != null:
			tela = arco.get_global_transform_with_canvas().origin
		black_veil.material.set_shader_parameter("origem", black_veil.get_global_transform_with_canvas().affine_inverse() * tela / black_veil.size)
	)
	dissolve_tween.tween_method(_set_dissolve_progress, 0.0, 1.0, dissolve_duration * 0.40)
	await dissolve_tween.finished
	# Restabelece o enquadramento antes da história.
	tremor.kill()
	camera.offset = camera_offset
	# Encerra o áudio antes da pausa em preto que antecede a história.
	collapse.stop()
	await get_tree().create_timer(black_hold_duration).timeout
	playing = false
	completed.emit()

## Aplica duas oscilações em ritmos diferentes para simular a vibração irregular da rocha.
func _shake(elapsed: float, camera: Camera2D, base_offset: Vector2) -> void:
	var progress := elapsed / dissolve_duration
	var envelope := smoothstep(0.0, 0.24, progress) * (1.0 - smoothstep(0.64, 1.0, progress))
	var horizontal := sin(elapsed * TAU * 11.0) + sin(elapsed * TAU * 17.0) * 0.35
	var vertical := sin(elapsed * TAU * 8.0) * 0.65 + sin(elapsed * TAU * 13.0) * 0.25
	camera.offset = base_offset + Vector2(horizontal, vertical) * shake_strength * envelope

# Atualiza o avanço do shader persistido na cena da sequência.
func _set_dissolve_progress(value: float) -> void:
	black_veil.material.set_shader_parameter("progress", value)
