# Controla o efeito de zoom aplicado à sala.
extends Node2D

## Fator de aproximação lido pelo controlador ao carregar a sala.
@export_range(1.0, 4.0, 0.1) var fator_zoom: float = 2.2
