# Arquitectura actual

## Objetivos

- Juego completo disponible sin conexión.
- Reglas fáciles de probar sin dispositivo ni plugins.
- Ninguna transmisión de datos de menores.
- UI adaptativa para teléfono/tableta y Android/Fire OS.
- Integraciones de tienda aisladas del juego cuando se implementen.

## Capas

```text
Screens / Widgets
       │
       ├── consumen controllers y coordinan navegación/animación
       ▼
Controllers (adaptadores observables de Flutter)
       │
       ▼
Models / game rules
       ▲
       │
Repositories ──> assets locales (hoy)
             └─> almacenamiento/adaptadores (futuro)
```

### `lib/app`

Compone `MaterialApp`, tema y dependencias raíz. No contiene reglas del juego.

### `lib/models`

Contiene `CardPair`, `CardPack`, `MemoryCard`, la máquina `GameState`, las
reglas puras de los cuatro juegos, `AvatarIdentity`, `ChildProfile` y los
desafíos adultos. Define identidades, fases e invariantes sin importar Flutter,
pantallas, navegación, audio, almacenamiento o IAP.

### `lib/controllers`

Adapta las reglas puras a mecanismos Flutter. `GameController` expone cambios con
`ChangeNotifier`; no contiene tiempos, diálogos ni decisiones visuales.

### `lib/repositories`

Traduce fuentes externas a modelos. `PackRepository` carga el catálogo incluido
en el bundle y `ProgressRepository` guarda el progreso local. La UI no debe
conocer SharedPreferences ni SDKs de tienda.

`ProgressRepository` conserva compatibilidad con el progreso individual previo.
`ProfileRepository` guarda hasta cuatro perfiles, avatar, perfil activo y
progreso separado mediante una interfaz pequeña; también migra el progreso v1
anterior al primer perfil. La UI no lee SharedPreferences directamente. El
servicio de compras y el backup usan gateways/cache inyectables para mantener el
plugin y el selector de archivos fuera de las reglas del dominio.

### `lib/services`

Durante el spike actual, `FreesoundCelebrationAudioService` reproduce el lote
local `candidate5` para los IDs del paquete. Las seis variantes de vaca se
conservan solo como referencia documentada; las capacidades de sonido animal y
voz se exponen por separado para que la UI no habilite controles sin recursos
reales.

`PurchaseService` adapta `in_app_purchase` a estados tipados y entitlements por
ID. `full_access_lifetime` concede todos los paquetes; un producto
`pack_<packId>` concede únicamente su paquete. `LocalBackupService` serializa
perfiles/progreso y nunca serializa derechos de compra.

`CelebrationAudioService` recibe solo IDs semánticos y textos con código de
idioma. El panel intenta un sonido de animal al abrir y expone repeticiones
separadas; si no hay reproductor o clips disponibles, los controles quedan
deshabilitados y muestran `Audio próximamente`.

### `lib/screens` y `lib/widgets`

Las pantallas coordinan flujos y efectos temporales. Los widgets representan
estado recibido y emiten intenciones. Deben conservar targets táctiles grandes,
contraste, semántica y ausencia de caminos accidentales hacia contenido adulto.

## Flujo de partida actual

1. `ProfileRepository` carga el perfil activo o presenta la selección local de
   hasta cuatro perfiles; el avatar acompaña el flujo.
2. `PackRepository` carga y decodifica `packs.json`.
3. La selección de nivel toma 4, 6 u 8 pares del paquete Granja.
4. `GameState` duplica y baraja cada concepto.
5. El motor avanza por `idle`, `oneRevealed`, `resolving`, `celebrating` y
   `complete`; durante las tres últimas no acepta nuevas cartas.
6. Tras la pausa visual, las cartas se marcan como pareja o vuelven a ocultarse.
7. Una coincidencia abre la celebración ES/EN; permanece hasta que el niño usa
   Cerrar (X o barrera) y luego se confirma su final.
8. Cuando todas están emparejadas, se registra el nivel en el perfil activo, se
   muestra el final y se vuelve a nivel.

## Invariantes

- Cada instancia de carta posee un `instanceId` único dentro del mazo.
- Un concepto aparece exactamente dos veces en una partida.
- Solo cartas ocultas pueden revelarse.
- Nunca hay más de dos cartas en estado `revealed`.
- Mientras se resuelve una pareja no se aceptan taps.
- Una carta `matched` no vuelve a estar oculta.
- Completar un nivel registra el progreso como una operación idempotente.

## Errores y ciclo de vida

Un error al cargar o validar el catálogo presenta un mensaje genérico con acción
de reintento; los detalles técnicos no llegan a la UI infantil. Ya existe una
prueba de dispose durante la comparación, pero antes de release se necesitan
pruebas de pausa/reanudación en dispositivo. Los timers y listeners de widgets
deben cancelarse al desmontar, y todo uso de `BuildContext` tras `await` debe
comprobar `mounted`.

## Evolución prevista

1. Terminar vertical slice: audio, assets finales y pruebas en dispositivo.
2. Añadir repositorio local versionado para progreso.
3. Añadir perfiles solo según el alcance aprobado.
4. Implementar gate parental.
5. Implementar `PurchaseService` por plataforma y un resolver puro de
   entitlements restaurables.

No introducir una capa antes de que su fase esté activa. La arquitectura es una
frontera para reducir acoplamiento, no una invitación a generar archivos vacíos.
