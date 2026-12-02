# CLAUDE.md — TaskTrack

Reglas obligatorias para crear, modificar o refactorizar código en este proyecto.

## Proyecto

- App SwiftUI con dos targets: `TaskTrack/` (iOS) y `TaskTrackWatch Watch App/` (watchOS).
- Solo SwiftUI. No usar UIKit ni WatchKit en vistas.
- Persistencia: SwiftData (solo en la capa `Data/`).
- Concurrencia: Swift Concurrency (`async/await`). El target iOS usa `MainActor` como aislamiento por defecto.
- Modo de color: solo light y dark.

## Flujo de trabajo

1. **Investigar con `graphify`** antes de leer o editar código.
2. **Ubicar con `rtk`** (`rtk grep`, `rtk find`, `rtk read`).
3. Usar `Read` nativo solo con una ruta exacta ya conocida.
4. Preguntar antes de modificar o eliminar código, archivos o comentarios que no forman parte de la petición.
5. Compilar el scheme afectado antes de dar la tarea por terminada.

Prohibido: `grep`, `find`, `cat`, `head`, `tail`, `rg` y `git status` sin el prefijo `rtk`.

## Investigación con graphify

El grafo vive en `graphify-out/` (`graph.json`, `GRAPH_REPORT.md`).

```bash
graphify query "¿cómo se construye TaskListViewModel?"
graphify explain "ProjectFormViewModel"
graphify path "TaskFormView" "SaveTaskUseCase"
graphify affected "TTTheme"
graphify god-nodes
graphify update .
```

- Empezar por `graphify-out/GRAPH_REPORT.md` para orientarse.
- Usar `graphify affected` antes de cambiar un tipo compartido.
- Ejecutar `graphify update .` después de añadir, mover o eliminar archivos Swift.

<!-- rtk-instructions v2 -->
## Comandos con rtk

Todo comando de shell lleva el prefijo `rtk`, también dentro de cadenas con `&&`. La referencia completa de `rtk` está en `~/.claude/CLAUDE.md`.

```bash
rtk git status
rtk git diff
rtk git add <archivos> && rtk git commit -m "mensaje"
rtk ls TaskTrack
rtk find "*.swift" TaskTrack
rtk grep "ttThemeApp" TaskTrack
rtk read TaskTrack/DesignSystem/Theme/TTTheme.swift
xcodebuild -scheme TaskTrack -destination 'generic/platform=iOS Simulator' -quiet build 2>&1 | rtk grep -E "error:|BUILD"
xcodebuild -scheme TaskTrack -destination 'platform=iOS Simulator,name=iPhone 17' -quiet test 2>&1 | rtk grep -E "error:|failed|TEST"
```

`xcodebuild` es la excepción al prefijo `rtk`: `rtk err` y `rtk test` rompen el destino entre comillas. Filtrar su salida con `| rtk grep`.

## Arquitectura: MVVM

Cada pantalla tiene tres piezas:

| Pieza | Responsabilidad | Reglas |
|-------|-----------------|--------|
| `XxxView` | Dibuja estado y envía acciones | Sin lógica de negocio. Sin acceso a repositorios. Lee tokens del Design System. |
| `XxxViewModel` | Estado de la pantalla y acciones | `@Observable final class`. Estado expuesto con `private(set) var`. Recibe casos de uso por `init`. Métodos `async` para cargar y guardar. |
| Modelo | Datos de dominio | `struct` en `Domain/Entities/`. Sin imports de SwiftUI ni SwiftData. |

Reglas:

- La vista recibe su ViewModel creado por `ViewModelFactory` (`Core/DI/`).
- El ViewModel no importa SwiftUI salvo que necesite un tipo de SwiftUI concreto.
- El ViewModel nunca toca SwiftData. Usa casos de uso (`Domain/UseCases/`).
- Los casos de uso dependen de protocolos en `Domain/Repositories/`.
- Las implementaciones de repositorio viven en `Data/Repositories/` y mapean entidades con `Data/Mappers/`.
- Los errores se muestran desde el ViewModel con `errorMessage` + `isShowingError`.
- Cada vista nueva tiene `#Preview` con `ViewModelFactory.preview()` o datos de ejemplo.

Plantilla de ViewModel:

```swift
import Foundation

@Observable
final class TaskListViewModel {
    private(set) var tasks: [TaskItem] = []
    private(set) var isLoading = false
    private(set) var errorMessage = ""
    var isShowingError = false

    private let fetchTasks: FetchTasksUseCase

    init(fetchTasks: FetchTasksUseCase) {
        self.fetchTasks = fetchTasks
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            tasks = try await fetchTasks()
        } catch {
            present(error)
        }
    }

    private func present(_ error: Error) {
        errorMessage = error.localizedDescription
        isShowingError = true
    }
}
```

## Estructura de carpetas

Todo archivo nuevo va en su carpeta. No dejar archivos sueltos en la raíz del target.

```
<Target>/
├── App/                       Entrada (@main), ContentView, vistas de arranque
├── Core/
│   └── DI/                    AppDependencies, ViewModelFactory
├── Domain/
│   ├── Entities/              Modelos de dominio (struct)
│   ├── Errors/                DomainError
│   ├── Repositories/          Protocolos de repositorio
│   └── UseCases/<Feature>/    Un caso de uso por archivo
├── Data/
│   ├── Persistence/           SwiftData: @Model, PersistenceController
│   ├── Mappers/               Entidad SwiftData <-> dominio
│   └── Repositories/          Implementaciones SwiftData
├── DesignSystem/
│   ├── Foundation/            Colors, Typography, Spacing, Shapes, Glass
│   ├── Theme/                 TTTheme, Theme+Environment
│   └── Components/<Nombre>/   Componentes reutilizables (TTButton, Card...)
└── Presentation/
    ├── Navigation/            AppRoute, AppRouter
    └── Features/<Feature>/    XxxView.swift, XxxViewModel.swift, subvistas
```

- Una feature = una carpeta en `Presentation/Features/`.
- Un tipo principal por archivo. Nombre del archivo = nombre del tipo.
- El target iOS sigue la misma estructura que el Watch. Crear `Domain/`, `Data/` y `Core/` en iOS cuando la primera feature lo necesite.
- Los tests replican la carpeta del código que prueban.

## Design System

- Tema inyectado en la raíz con `.ttThemed()`.
- Leer tokens siempre así:

```swift
@Environment(\.ttThemeApp) private var theme
```

- Colores: `theme.colors.*`. Paleta en escala de grises, primario negro, pensada para Liquid Glass.
- Tipografía: `theme.typography.*` (Dynamic Type).
- Espaciado: `theme.spacing.*` (grid de 4 pt).
- Formas: `theme.shapes.*` (radios continuos).
- Superficies de vidrio: modificador `ttGlass`.

Prohibido en vistas de features:

- Colores literales (`.black`, `Color(red:...)`, hex).
- Tamaños de fuente fijos (`.system(size:)`).
- Números mágicos de padding o radio.

Si falta un token, añadirlo en `DesignSystem/Foundation/` y en `TTTheme` para light y dark. Los componentes reutilizables van en `DesignSystem/Components/<Nombre>/` con prefijo `TT` y su `#Preview`.

## Estilo de código

### Documentación (SwiftDoc)

Esta regla anula la de `~/.claude/CLAUDE.md` sobre `/** */`, que es estilo KDoc de Android.

- Documentar solo con SwiftDoc: `///` en la línea anterior a la declaración, con Markdown.
- Prohibido: `/** */`, `/* */` y comentarios `//` dentro del código.
- Documentar solo lo que aporta información que el nombre y la firma no dan: reglas de negocio, efectos secundarios, errores, valores límite, por qué de una decisión.
- No documentar lo obvio. `/// State for the list of tasks.` sobre `TaskListViewModel` sobra; mejor sin comentario.
- Primera línea: resumen de una frase. Si hace falta más, línea `///` vacía y luego la discusión.
- Funciones con parámetros, retorno o errores no evidentes usan los campos de Apple:

```swift
/// Trims the task title and saves the task.
///
/// - Parameter task: The task to insert, or to update when its identifier already exists.
/// - Returns: `true` when the task was saved.
/// - Throws: ``DomainError/emptyName`` if the trimmed title is empty.
```

- Con varios parámetros, usar `- Parameters:` y una línea `- nombre: descripción` por parámetro.
- Enlazar símbolos con doble acento grave: ``` ``TaskItem`` ```, ``` ``DomainError/projectNotFound`` ```.
- Código en línea con un acento grave: `` `nil` ``, `` `true` ``.
- Los tests no se documentan, salvo fakes o ayudas con comportamiento no obvio.

### General

- Conservar siempre la cabecera de archivo generada por Xcode. Es la única excepción a la regla de `//`.
- Preferir nombres claros y funciones privadas pequeñas a comentarios.
- Identificadores en inglés. Textos de UI con `LocalizedStringKey`.

## Antes de terminar

1. Compilar el scheme afectado (`TaskTrack` o `TaskTrackWatch Watch App`).
2. Ejecutar los tests del target si se tocó `Domain/`, `Data/` o un ViewModel.
3. Ejecutar `graphify update .` si cambió la estructura de archivos.
4. Revisar con `rtk git diff` que no hay comentarios `//`, `/** */` ni colores literales, y que la documentación usa `///`.
