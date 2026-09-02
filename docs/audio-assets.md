# Audio de prueba

Esta prueba incorpora seis variantes de sonido de vaca, locales y auditables,
para comparar el flujo completo sin red. No representa todavía el catálogo de
audio final.

| Orden | Archivo local | Fuente | Duración fuente | Licencia | Huella SHA-256 |
|---:|---|---|---:|---|---|
| 1 | `assets/audio/animals/cow.mp3` | [moo.wav — GoombaGuy](https://freesound.org/people/GoombaGuy/sounds/243343/) | 2.467 s | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `884F8732B185092E76CDE595A0A417115347FC5E67561F057CDE47DAE7E9FE0D` |
| 2 | `assets/audio/animals/cow_take3.mp3` | [Cow Mooing, Take 3 — TheKingOfGeeks360](https://freesound.org/people/TheKingOfGeeks360/sounds/847404/) | 1.304 s | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `DBD06063B4A2755FD9AAD069CA509FF4055136F1FBA14725BC5EF296ACD251E2` |
| 3 | `assets/audio/animals/cow_synthesized.mp3` | [Synthesized Mooing Sound — IndyArts](https://freesound.org/people/IndyArts/sounds/777570/) | 2.969 s | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `320635A3C088C50090B6E500218CFF42EE9D8500DBA8ADDC1BB81AE368FCCBA4` |
| 4 | `assets/audio/animals/cow_moan_jarred.mp3` | [Cow — Moan 1 — JarredGibb](https://freesound.org/people/JarredGibb/sounds/233141/) | 1.536 s | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `D24EC2ABADFD889192B4D33842D49B38BA2D4F3A754D4485FFB1D56948EDFFD1` |
| 5 | `assets/audio/animals/cow_moo_manofham.mp3` | [Moo 1 — Moo Moo the Cow — manofham](https://freesound.org/people/manofham/sounds/700378/) | 2.056 s | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `CE539E9083ED55FD4A448EE91C03CA6ED09851F189FD2519B1493424C6164F39` |
| 6 | `assets/audio/animals/cow_moo_invertedturtle.mp3` | [Cow Moo — invertedturtle](https://freesound.org/people/invertedturtle/sounds/546481/) | 1.429 s | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | `286F307804383A5B1C7965A79717C1D3D4C7BC2EBB79A6FA96E2505E279B2042` |

Previews MP3 descargados, en el mismo orden:

1. `https://cdn.freesound.org/previews/243/243343_2073169-hq.mp3`
2. `https://cdn.freesound.org/previews/847/847404_15895934-hq.mp3`
3. `https://cdn.freesound.org/previews/777/777570_15627700-hq.mp3`
4. `https://cdn.freesound.org/previews/233/233141_4056007-hq.mp3`
5. `https://cdn.freesound.org/previews/700/700378_13818935-hq.mp3`
6. `https://cdn.freesound.org/previews/546/546481_11588763-hq.mp3`

Los seis archivos incluidos son previews MP3 de alta calidad publicados por
Freesound. El orden de la tabla es el orden de reproducción: el primero suena
automáticamente al abrir una celebración y cada toque en `Sonido del animal`
avanza al siguiente; después del sexto vuelve al primero. No existe una lista
finita de "todos" los mugidos de Freesound: esta es una selección corta y
auditable para comparar variantes sin inflar el APK.

Las URLs de preview son las publicadas por cada página de Freesound. Antes de
sustituir estos candidatos por audio final se debe revisar de nuevo la licencia
y conservar la procedencia del archivo elegido.

## Alcance de la prueba

- La app reproduce `cow.mp3` al abrir la celebración de una pareja `cow`.
- El botón `Sonido del animal` permite avanzar por las seis variantes mientras
  el panel permanece abierto.
- Las voces `Español` e `Inglés` siguen deshabilitadas y muestran el fallback
  visual porque aún no hay clips licenciados.
- El recurso está declarado como asset de Flutter; la prueba no descarga ni
  transmite audio durante el juego.

El reproductor usado para este spike es `audioplayers` 6.8.1, publicado bajo
MIT. Se añadió únicamente para validar reproducción de un asset corto en
Android; la elección definitiva para Android y Fire OS queda pendiente del
spike de latencia y ciclo de vida de la Fase D.
