# CLAUDE.md — TaskTrack

Reglas obligatorias para crear, modificar o refactorizar código en este proyecto.

## Proyecto

- App SwiftUI con dos targets: `TaskTrack/` (iOS) y `TaskTrackWatch Watch App/` (watchOS).
- Solo SwiftUI. No usar UIKit ni WatchKit en vistas.
- Persistencia: SwiftData (solo en la capa `Data/`).
- Concurrencia: Swift Concurrency (`async/await`). El target iOS usa `MainActor` como aislamiento por defecto.
- Modo de color: solo light y dark.

## Flujo de trabajo

1. El orquestador y los especialistas consultan primero el grafo existente antes de explorar, revisar o editar código. Reutilizar la consulta recibida en el encargo y ampliar solo para una duda nueva.
2. **Ubicar con `rtk`** (`rtk grep`, `rtk find`, `rtk read`).
3. Usar `Read` nativo solo con una ruta exacta ya conocida.
4. Preguntar antes de modificar o eliminar código, archivos o comentarios que no forman parte de la petición.
5. Compilar el scheme afectado antes de dar la tarea por terminada.

Prohibido: `grep`, `find`, `cat`, `head`, `tail`, `rg` y `git status` sin el prefijo `rtk`.

## Investigación con graphify

El grafo vive en `graphify-out/` (`graph.json`, `GRAPH_REPORT.md`).

```bash
rtk proxy graphify query "¿cómo se construye TaskListViewModel?"
rtk proxy graphify explain "ProjectFormViewModel"
rtk proxy graphify path "TaskFormView" "SaveTaskUseCase"
rtk proxy graphify affected "TTTheme"
rtk proxy graphify god-nodes
rtk proxy graphify update .
```

- Empezar con una consulta concreta y un presupuesto corto (p. ej., `--budget 600`). Leer únicamente las rutas pertinentes. Si una ruta del grafo ha cambiado, confirmarla con RTK.
- Usar `graphify affected` antes de cambiar un tipo compartido.
- El orquestador ejecuta `rtk proxy graphify update .` una vez al cierre de los cambios de código. Si RTK o graphify fallan, diagnosticar y comunicar el bloqueo.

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
rtk proxy xcodebuild -scheme TaskTrack -destination 'generic/platform=iOS Simulator' -quiet build
rtk proxy xcodebuild test -scheme TaskTrack -testPlan TaskTrack-Unit -destination 'platform=iOS Simulator,name=iPhone Air' -quiet
rtk proxy swift test --package-path Packages/TaskTrackKit
```

Usar el comando dedicado de RTK cuando exista y `rtk proxy <comando>` en los demás casos. Con Xcode, usar `rtk proxy xcodebuild` y comprobar su código de salida.

## MVVM + Clean Architecture

Presentación depende de Domain. Data implementa los contratos de Domain y concentra SwiftData. Domain permanece independiente de presentación y persistencia. La composición de dependencias conecta las implementaciones concretas con sus consumidores.

Seis capas. Domain, Data y Shared son módulos del paquete `Packages/TaskTrackKit`, así que el compilador impide las importaciones prohibidas.

| Capa | Ubicación | Puede importar | Nunca importa |
|------|-----------|----------------|---------------|
| Domain | `Packages/TaskTrackKit/Sources/Domain` | Foundation | SwiftUI, SwiftData, Data |
| Data | `Packages/TaskTrackKit/Sources/Data` | Domain, SwiftData | SwiftUI |
| Shared | `Packages/TaskTrackKit/Sources/Shared` | Foundation, SwiftUI (extensiones de valor) | Domain, Data |
| Presentation | `<Target>/Presentation/Features` | Domain, Shared | Data, SwiftData |
| Navigation | `<Target>/Navigation` | Domain (IDs) | Data, SwiftData |
| Design System | `<Target>/DesignSystem` | SwiftUI, Shared | Domain, Data |
| Composición | `<Target>/App/DI` | Todas | — |

### Inyección de dependencias

- `AppContainer` (`App/DI/`) es la raíz de composición. Es el único tipo de la app que importa `Data`. Crea los repositorios SwiftData y expone cada caso de uso como `any XxxUseCase`, creado una sola vez con `lazy`.
- Variantes: `AppContainer.live()` (store en disco), `.inMemory()` (tests) y `.preview()` (datos de ejemplo). En tests de ViewModel, `AppContainer(taskRepository:projectRepository:)` recibe los fakes de `TestSupport`.
- `ViewModelFactory` recibe el `AppContainer` y solo arma ViewModels.
- Para agregar un caso de uso:
  1. Crear el protocolo y su `Default…` en `Domain/UseCases/<Feature>/`, uno por archivo, con `callAsFunction`.
  2. Registrarlo en `AppContainer` de cada app que lo use.
  3. Inyectarlo desde `ViewModelFactory`.

Reutilizar los tipos del módulo propietario. Añadir una capa, protocolo o dependencia solo cuando resuelva una necesidad del cambio. Una subvista que solo presenta datos recibe valores y acciones de su pantalla.

En una pantalla con estado y acciones:

| Pieza | Responsabilidad | Reglas |
|-------|-----------------|--------|
| `XxxView` | Dibuja estado y envía acciones | Sin lógica de negocio. Sin acceso a repositorios. Lee tokens del Design System. |
| `XxxViewModel` | Estado de la pantalla y acciones | `@Observable final class`. Estado expuesto con `private(set) var`. Recibe casos de uso por `init`. Métodos `async` para cargar y guardar. |
| Modelo | Datos de dominio | `struct` en `Domain/Entities/`. Sin imports de SwiftUI ni SwiftData. |

Reglas:

- La vista recibe su ViewModel creado por `ViewModelFactory` (`App/DI/`).
- El ViewModel depende de protocolos (`any FetchTasksUseCase`), nunca de implementaciones `Default…`.
- El ViewModel no importa SwiftUI salvo que necesite un tipo de SwiftUI concreto.
- El ViewModel nunca toca SwiftData. Usa casos de uso (`Domain/UseCases/`).
- Los casos de uso dependen de protocolos en `Domain/Repositories/`.
- Las implementaciones de repositorio viven en `Data/Repositories/` y mapean entidades con `Data/Mappers/`.
- Los errores se muestran desde el ViewModel con `errorMessage` + `isShowingError`.
- Cada vista nueva tiene `#Preview` con `ViewModelFactory.preview()` o datos de ejemplo.

Plantilla de ViewModel:

```swift
import Domain
import Foundation

@Observable
final class TaskListViewModel {
    private(set) var tasks: [TaskItem] = []
    private(set) var isLoading = false
    private(set) var errorMessage = ""
    var isShowingError = false

    private let fetchTasks: any FetchTasksUseCase

    init(fetchTasks: any FetchTasksUseCase) {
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

### Local-first

Para los datos que gestiona el usuario, el repositorio local es la fuente de verdad. Consultar, crear, editar y eliminar debe funcionar sin conexión. Confirmar el guardado en la interfaz solo tras persistir el cambio. Si falla, conservar la entrada recuperable e informar del error. Incorporar sincronización únicamente si forma parte de la petición y mantener disponible la operación local.

## Estructura de carpetas

Todo archivo nuevo va en su carpeta. No dejar archivos sueltos en la raíz del target.

```
Packages/TaskTrackKit/
├── Sources/
│   ├── Domain/                Entities, Errors, Repositories (protocolos), UseCases/<Feature>/
│   ├── Data/                  Persistence (@Model, PersistenceController, SampleData), Mappers, Repositories
│   └── Shared/                Extensiones transversales sin lógica de negocio
└── Tests/
    ├── DomainTests/           Casos de uso con fakes
    ├── DataTests/             Repositorios SwiftData en memoria (tag slow)
    └── TestSupport/           Tags, fakes de repositorio
<Target>/                      TaskTrack o TaskTrackWatch Watch App
├── App/                       Entrada (@main), ContentView, vistas de arranque
│   └── DI/                    AppContainer, ViewModelFactory
├── Navigation/                AppRoute, AppRouter, RouteDestination
├── DesignSystem/
│   ├── Foundation/            Colors, Typography, Spacing, Shapes, Glass
│   ├── Theme/                 TTTheme, Theme+Environment
│   └── Components/<Nombre>/   Componentes reutilizables (TTButton, CardView...)
└── Presentation/
    └── Features/<Feature>/    XxxView.swift, XxxViewModel.swift, subvistas
TestPlans/                     TaskTrack-Unit, TaskTrack-Fast, TaskTrack-UI, TaskTrackWatch-Unit, TaskTrackWatch-Fast
documentation/                 Vault de Obsidian
```

- Una feature = una carpeta en `Presentation/Features/`.
- Un tipo por archivo. Nombre del archivo = nombre del tipo. Solo los helpers `private` de `#Preview` comparten archivo.
- Domain, Data y Shared viven en `Packages/TaskTrackKit/`. Sus tipos usados por la app son `public`. Comprobar el módulo propietario antes de añadir un tipo al target.
- Los tests replican la carpeta del código que prueban.

## Testing (Swift Testing)

Seguir la guía de Apple (developer.apple.com/documentation/testing). Sin XCTest en tests unitarios.

- Suite: `struct XxxTests` con `@Suite("Nombre legible", .tags(...))`. Las suites de la app llevan `@MainActor`.
- Test: función en lowerCamelCase que describe el comportamiento y nombre legible: `@Test("Saving a blank title throws emptyName")`.
- Un archivo por suite, en la carpeta espejo del código probado.
- Tags en `Packages/TaskTrackKit/Tests/TestSupport/Tags/Tag+TaskTrack.swift`, declaradas `nonisolated` con `@Tag`. Las tags de la suite se heredan.

| Grupo | Tags |
|-------|------|
| Capa | `domain`, `data`, `presentation` |
| Tipo | `useCase`, `repository`, `viewModel`, `persistence` |
| Feature | `tasks`, `projects`, `pomodoro` |
| Velocidad | `slow` (SwiftData o timers reales) |

- Usar `arguments:` para validaciones, `#require` para opcionales y `#expect(throws:)` para errores.
- Fakes compartidos en `TestSupport/Fakes/`. No usar SwiftData en tests de ViewModel.

| Test plan | Scheme | Contenido |
|-----------|--------|-----------|
| `TaskTrack-Unit` (por defecto) | TaskTrack | `TaskTrackTests` con cobertura |
| `TaskTrack-Fast` | TaskTrack | `TaskTrackTests` sin tag `slow` |
| `TaskTrack-UI` | TaskTrack | `TaskTrackUITests` |
| `TaskTrackWatch-Unit` (por defecto) | TaskTrackWatch Watch App | `TaskTrackWatch Watch AppTests` con cobertura |
| `TaskTrackWatch-Fast` | TaskTrackWatch Watch App | Sin tag `slow` |

Los tests del paquete (`DomainTests`, `DataTests`) corren con `swift test --package-path Packages/TaskTrackKit`, sin simulador.

## Documentación (vault de Obsidian)

- El vault vive en `documentation/`. Inicio: `documentation/README.md`.
- Toda feature, caso de uso relevante, ADR, bug o change request tiene su nota, creada desde `documentation/99-Templates/`.
- Frontmatter obligatorio y tags jerárquicas (`type/…`, `layer/…`, `feature/…`, `platform/…`, `status/…`). Taxonomía en `documentation/00-Meta/Tags.md`.
- Documentación detallada con tablas y diagramas en bloques `d2`. Sin secciones de resumen.
- Enlazar cada nota con su `_Index` (MOC) y con las notas relacionadas mediante wikilinks.
- Validar cada bloque `d2` con la CLI `d2` antes de terminar.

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

En este proyecto, usar exclusivamente SwiftDoc de línea (`///`) encima de la declaración cuando el lector necesite conocer un contrato que la firma no expresa. Por ejemplo, documentar qué ocurre con las tareas al eliminar su proyecto. Si el nombre, la firma y los tests ya explican el comportamiento, omitir el comentario.

- Describir el comportamiento en una frase. Añadir `- Parameter`, `- Returns` o `- Throws` únicamente cuando aporten información específica.
- Evitar comentarios de bloque, explicaciones paso a paso y documentación que repita nombres o aserciones. Aplicar el mismo criterio a producción, pruebas y ejemplos Swift del vault.
- Conservar las cabeceras existentes de Xcode y las directivas que necesita la herramienta, como `swift-tools-version` en el manifiesto del paquete.

### General

- Preferir nombres claros y funciones privadas pequeñas a comentarios.
- Identificadores en inglés. Textos de UI con `LocalizedStringKey`.

## Antes de terminar

1. Compilar el scheme afectado (`TaskTrack` o `TaskTrackWatch Watch App`).
2. Ejecutar `swift test --package-path Packages/TaskTrackKit` si se tocó Domain o Data, y el test plan `-Unit` del scheme si se tocó un ViewModel.
3. Actualizar la nota del vault afectada.
4. El orquestador actualiza el grafo si cambió código.
5. Revisar el diff y los archivos nuevos del encargo. Comprobar que cada comentario añadido explica un contrato necesario y usa SwiftDoc, que las dependencias respetan las capas y que el flujo local afectado funciona sin red. Eliminar abstracciones sin uso concreto y comprobar los tokens del Design System en las vistas modificadas.
