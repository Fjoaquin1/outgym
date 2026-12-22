# Atajo "Outgym Watch" (Apple Watch → Outgym)

El Atajo toma tu último entreno de la app Salud (lo registra el Watch) y copia al portapapeles una línea así:

    OUTGYM|520|48|141|172|Fuerza|2026-12-22
    (kcal activas | minutos | pulso promedio | pulso máximo | tipo | fecha)

Después, en Outgym tocás **⌚ Watch → Pegar desde el portapapeles**.

> Los nombres de las acciones pueden variar un poco según tu versión de iOS e idioma.
> La primera vez, iOS te pide permiso para leer datos de Salud: aceptá.

## Crear el Atajo (una sola vez, ~5 min)

App **Atajos** → **+** → nombre: `Outgym Watch`. Agregá estas acciones en orden:

1. **Buscar muestras de salud** (Find Health Samples)
   - Tipo: **Entrenamientos** (Workouts)
   - Filtro: Fecha de inicio **es hoy**
   - Ordenar por: Fecha de inicio, **más reciente primero**
   - Límite: **1**
   - Tocá el resultado y poné nombre a la variable: `Entreno`

2. **Obtener detalles de muestras de salud** → entrada `Entreno` → detalle **Energía activa** → variable `Kcal`
3. **Obtener detalles de muestras de salud** → `Entreno` → **Duración** → variable `Seg`
   - Después **Calcular** `Seg ÷ 60` y **Redondear** a 0 decimales → variable `Min`
4. **Obtener detalles de muestras de salud** → `Entreno` → **Tipo de entrenamiento** → variable `Tipo`
5. **Obtener detalles de muestras de salud** → `Entreno` → **Fecha de inicio** → variable `Ini`
6. **Obtener detalles de muestras de salud** → `Entreno` → **Fecha de finalización** → variable `Fin`
7. **Buscar muestras de salud**
   - Tipo: **Frecuencia cardíaca**
   - Filtros: Fecha de inicio **es posterior a** `Ini` · Fecha de inicio **es anterior a** `Fin`
   - Variable: `Pulsos`
8. **Obtener detalles de muestras de salud** → `Pulsos` → **Valor** → variable `Valores`
9. **Calcular estadísticas** → **Promedio** de `Valores` → **Redondear** a 0 decimales → variable `PulsoProm`
10. **Calcular estadísticas** → **Máximo** de `Valores` → **Redondear** → variable `PulsoMax`
11. **Dar formato a la fecha** → Fecha actual → formato **Personalizado** `yyyy-MM-dd` → variable `Fecha`
12. **Texto** con este contenido (cada palabra en azul es una variable que insertás):

        OUTGYM|Kcal|Min|PulsoProm|PulsoMax|Tipo|Fecha

13. **Copiar al portapapeles** (la entrada es el Texto del paso anterior)
14. **Mostrar notificación**: `Listo. Abrí Outgym y tocá ⌚ Watch`

Probalo: corré el Atajo después de un entreno y fijate que en el portapapeles quede una línea que empiece con `OUTGYM|`.

## Automatizarlo (opcional)

Atajos → pestaña **Automatización** → **+** → disparador **Entrenamiento** (Workout) → **Al terminar** → acción **Ejecutar atajo** `Outgym Watch` → **Ejecutar inmediatamente**.
(Si tu iOS no tiene ese disparador, corré el Atajo a mano o ponelo en la pantalla de inicio.)

## Si algo no anda
- **No pega**: iOS pide confirmar "Pegar" la primera vez. Si lo rechazaste, pegá el texto en el cuadro de la app.
- **Pulso en 0**: el Watch no grabó pulso en esa ventana de tiempo, o falta el permiso de Salud para Atajos.
- **Fecha equivocada**: el Atajo usa la fecha de hoy. Si importás un entreno de ayer, editá la última parte del texto (`aaaa-mm-dd`).
