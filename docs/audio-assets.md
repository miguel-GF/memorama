# Audio de prueba

Esta primera prueba incorpora un único sonido animal real y local para validar
el flujo completo sin red. No representa todavía el catálogo de audio final.

| ID | Archivo local | Fuente | Licencia | Huella SHA-256 |
|---|---|---|---|---|
| `cow` | `assets/audio/animals/cow.mp3` | [moo.wav de GoombaGuy en Freesound](https://freesound.org/people/GoombaGuy/sounds/243343/) | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `884F8732B185092E76CDE595A0A417115347FC5E67561F057CDE47DAE7E9FE0D` |

El archivo incluido es el preview MP3 de alta calidad publicado por Freesound:
`https://cdn.freesound.org/previews/243/243343_2073169-hq.mp3`. La página de la
fuente identifica al autor como GoombaGuy, describe el sonido como un mugido de
vaca, indica 2.467 s y marca el recurso como Creative Commons 0. El preview se
usa solo para esta prueba; antes de sustituirlo por audio final se debe revisar
de nuevo la licencia y conservar la procedencia del archivo elegido.

## Alcance de la prueba

- La app reproduce `cow.mp3` al abrir la celebración de una pareja `cow`.
- El botón `Sonido del animal` permite repetirlo mientras el panel permanece
  abierto.
- Las voces `Español` e `Inglés` siguen deshabilitadas y muestran el fallback
  visual porque aún no hay clips licenciados.
- El recurso está declarado como asset de Flutter; la prueba no descarga ni
  transmite audio durante el juego.

El reproductor usado para este spike es `audioplayers` 6.8.1, publicado bajo
MIT. Se añadió únicamente para validar reproducción de un asset corto en
Android; la elección definitiva para Android y Fire OS queda pendiente del
spike de latencia y ciclo de vida de la Fase D.
