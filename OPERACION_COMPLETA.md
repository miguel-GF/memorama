# Operación completa · Memo Granja (memorama)

Cómo levantarlo, sus variables y secretos, servicios conectados y cómo publicarlo. Vigente al **14-dic-2026**.

> **Aquí no hay secretos.** Cada variable dice *dónde vive* su valor. Nunca pegues valores reales en este archivo.

## 1. Qué es

Memorama infantil bilingüe (3 a 6 años) sin cuentas, anuncios ni analítica; todo queda en el dispositivo.

**Tecnología:** Flutter; compras dentro de la app con `in_app_purchase` (Google Play).

## 2. Levantar en tu PC

Flutter **3.44.8** fijado en `.fvmrc`. Siempre con FVM (ver `C:\laragon\www\GUIA_FVM_PARA_IAS.md`):

```powershell
fvm flutter --version        # debe decir 3.44.8
fvm flutter pub get
fvm flutter analyze
fvm flutter test
fvm flutter run              # en un emulador o celular conectado
```

## 3. Variables de entorno y secretos

Sin variables ni secretos: no tiene backend.

## 4. Servicios externos y accesos

| Servicio | Para qué |
|---|---|
| Google Play | Distribución y compras |
| GitHub | Código (`miguel-GF/memorama`) |

## 5. Publicar

Pendiente: productos en Play Console y validación física de compras (ver `docs/`).

## 6. Notas

- Los archivos reales `.env` / `.dev.vars` nunca se versionan; los respaldos `.zip` fechados y las bases locales tampoco.
- Antes de editar: `README.md`, `docs/README.md`, `docs/architecture.md` y `docs/plan-v1.md` (`AGENTS.md`).
