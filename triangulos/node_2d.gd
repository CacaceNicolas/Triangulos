extends Node2D

var tamaño_cuadricula: int = 5
var separacion: float = 100.0
var puntos: Array[Vector2] = []
var triangulos: Array = []
var triangulos_filtrados: Array = []
var indice_actual: int = 0
var temporizador: Timer = null

# Conteo por tipo
var conteos := {
	"Isosceles": 0,
	"Escaleno": 0,
	"Rectangulo": 0
}

# Botones toggle
@onready var boton_isosceles: Button = $Button
@onready var boton_escaleno: Button = $Button3
@onready var boton_rectangulo: Button = $Button4
# Botón de reinicio
@onready var boton_reiniciar: Button = $button_reiniciar

func _ready():
	generar_puntos()
	generar_triangulos()
	filtrar_triangulos_segun_botones()
	
	# Configurar timer
	temporizador = Timer.new()
	temporizador.wait_time = 0.05
	temporizador.one_shot = false
	temporizador.timeout.connect(_cuando_temporizador)
	add_child(temporizador)
	temporizador.start()
	
	# Conectar botón de reinicio
	boton_reiniciar.pressed.connect(_reiniciar)

func generar_puntos():
	puntos.clear()
	for y in range(tamaño_cuadricula):
		for x in range(tamaño_cuadricula):
			puntos.append(Vector2(x * separacion, y * separacion))

func generar_triangulos():
	triangulos.clear()
	var total_puntos := puntos.size()
	for i in range(total_puntos):
		for j in range(i+1, total_puntos):
			for k in range(j+1, total_puntos):
				if not son_colineales(puntos[i], puntos[j], puntos[k]):
					triangulos.append([puntos[i], puntos[j], puntos[k]])

func son_colineales(a: Vector2, b: Vector2, c: Vector2) -> bool:
	return abs((b.x - a.x) * (c.y - a.y) - (c.x - a.x) * (b.y - a.y)) < 0.001

func redondear(valor: float, decimales: int) -> float:
	var factor = pow(10, decimales)
	return round(valor * factor) / factor

func filtrar_triangulos_segun_botones():
	triangulos_filtrados.clear()
	conteos = {"Isosceles": 0, "Escaleno": 0, "Rectangulo": 0}
	
	for t in triangulos:
		var lado_a = redondear(t[0].distance_to(t[1]), 4)
		var lado_b = redondear(t[1].distance_to(t[2]), 4)
		var lado_c = redondear(t[2].distance_to(t[0]), 4)
		
		var lados = [lado_a, lado_b, lado_c]
		lados.sort()
		var tol = 0.001
		
		# Omitir equiláteros
		if abs(lado_a - lado_b) < tol and abs(lado_b - lado_c) < tol:
			continue
		
		var es_isosceles = abs(lado_a - lado_b) < tol or abs(lado_b - lado_c) < tol or abs(lado_a - lado_c) < tol
		var es_rectangulo = abs(pow(lados[0], 2) + pow(lados[1], 2) - pow(lados[2], 2)) < tol
		var es_escaleno = not es_isosceles
		
		var agregar := false
		
		if es_isosceles and boton_isosceles.button_pressed:
			conteos["Isosceles"] += 1
			agregar = true
		if es_escaleno and boton_escaleno.button_pressed:
			conteos["Escaleno"] += 1
			agregar = true
		if es_rectangulo and boton_rectangulo.button_pressed:
			conteos["Rectangulo"] += 1
			agregar = true
		
		if agregar:
			triangulos_filtrados.append(t)

func _cuando_temporizador():
	if indice_actual < triangulos_filtrados.size() - 1:
		indice_actual += 1
		queue_redraw()
	else:
		temporizador.stop()
		queue_redraw()
		print("Total filtrado: ", triangulos_filtrados.size())
		print("Conteo filtrado: ", conteos)

func _draw():
	for p in puntos:
		draw_circle(p, 5, Color(1,1,1))
	
	if indice_actual < triangulos_filtrados.size():
		var tri = triangulos_filtrados[indice_actual]
		draw_line(tri[0], tri[1], Color(1,0,0), 2)
		draw_line(tri[1], tri[2], Color(1,0,0), 2)
		draw_line(tri[2], tri[0], Color(1,0,0), 2)

func _reiniciar():
	indice_actual = 0
	filtrar_triangulos_segun_botones()
	
	if not temporizador.is_stopped():
		temporizador.stop()
	if not triangulos_filtrados.is_empty():
		temporizador.start()
