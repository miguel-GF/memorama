# Minijuegos lógicos

Esta iteración prepara dos minijuegos como reglas puras. No agrega pantallas,
rutas, timers ni dependencias nuevas; la UI se conectará en una fase posterior.

## ¿Quién hace ese sonido?

`SoundMatchGame` recibe rondas con un `targetId` y entre dos y varias opciones
de IDs animales. Un controller reproducirá el sonido del objetivo mediante el
servicio de audio y mostrará las opciones visuales.

- Una respuesta incorrecta devuelve `incorrect` y no cambia ronda ni puntaje.
- Una respuesta correcta avanza a la siguiente ronda.
- La última respuesta devuelve `completed`.
- Un ID que no pertenece a las opciones, o cualquier toque después de terminar,
  devuelve `ignored`.
- `fromAnimalIds` permite generar rondas reproducibles con `Random` inyectado.

## Ordena la granja

`FarmOrderGame` recibe elementos con un ID y un `rank`. El niño coloca de menor
a mayor rango; por ejemplo, una secuencia de cantidades, tamaños o momentos del
día puede expresarse con los mismos objetos sin cambiar las reglas.

- La lista correcta se deriva ordenando por `rank`.
- Una posición equivocada devuelve `wrongPosition` y no elimina el elemento.
- Una posición válida devuelve `placed`; la última devuelve `completed`.
- IDs desconocidos, elementos repetidos y toques posteriores a completar son
  `ignored`.
- No hay vidas, castigos ni límite de tiempo.

Ambos modelos viven en `lib/models/` y no conocen Flutter, reproducción,
almacenamiento ni navegación. Sus invariantes y transiciones están cubiertas en
`test/models/sound_match_game_test.dart` y
`test/models/farm_order_game_test.dart`.
