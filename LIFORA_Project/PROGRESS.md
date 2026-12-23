# PROGRESS — LIFORA

Estado a 2026-12-15. Entorno de generación: Linux, SIN Xcode/Swift → NADA ha sido compilado ni ejecutado.

## Implementado, pendiente de verificación (escrito, sin compilar)
- Estructura de proyecto + `project.yml` (XcodeGen, iOS 17, bundle id provisional)
- Modelos SwiftData: TaskItem, Habit, HabitLog, FocusSession
- Sistema de diseño mínimo (colores, Card, ProgressRing)
- Pestañas: Hoy, Tareas (crear, completar, archivar, eliminar, buscar), Hábitos (crear, registrar hoy, racha, pausar), Concentración (temporizador por fechas persistidas, historial básico)
- HabitCalculator (rachas, cumplimiento, días no programados) + 8 tests XCTest

## No implementado
Onboarding, Planificador/calendario, Objetivos, Diario, Rutinas, Desafíos, gamificación, Estadísticas (Charts), Revisión semanal, Inbox, búsqueda global,
notificaciones, widgets, App Intents, EventKit, exportación/importación, biometría, StoreKit 2/Premium, localización (6 idiomas), iPad, icono,
materiales App Store, textos legales, scripts, CI, UI tests, recurrencia de tareas, subtareas, categorías/etiquetas.

## Bloqueos externos
Compilar/probar requiere macOS + Xcode 15+. Firma requiere tu Team ID y cuenta de Apple Developer. Bundle id y precios son provisionales.

## Siguiente paso
En el Mac: `brew install xcodegen && xcodegen generate && open LIFORA.xcodeproj`, compilar y ejecutar tests (⌘U). Pegar errores de compilación para corregirlos, y continuar por Onboarding → Objetivos → Estadísticas.
