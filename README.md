# flutter-bloc-state-lab

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)
![BLoC](https://img.shields.io/badge/flutter__bloc-9.x-02569B?style=flat-square)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=flat-square&logo=dart&logoColor=white)
![CI](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white)

A dedicated **state management exploration & practice lab** built exclusively with **BLoC & Cubit**.  
Every real-world pattern is isolated in its own numbered topic folder under [`lib/labs/`](lib/labs) with an interactive playground UI, a live **`BlocObserver` inspector panel**, and automated **`bloc_test`** verification.

## Screenshots & Demo

![BLoC State Lab Demo](docs/screenshots/demo.gif)

| Cubit vs BLoC + Live Observer | Concurrency Transformers | Dart 3 Sealed States |
| :---: | :---: | :---: |
| ![Overview](docs/screenshots/01_overview.png) | ![Concurrency](docs/screenshots/02_concurrency.png) | ![Sealed States](docs/screenshots/03_sealed_states.png) |

## Architecture: Decoupled Data & Event Flow

```mermaid
flowchart LR
  UI["Flutter Widgets<br/>(BlocBuilder / BlocConsumer)"] -->|Events / Methods| B["BLoC / Cubit<br/>(EventTransformer)"]
  B -->|Calls| R["Repository / Stream"]
  R -->|Data / Broadcast| B
  B -->|Immutable State| UI
  B -.->|onEvent / onTransition / onError| O["Global AppBlocObserver"]
```

## Topic-Wise Labs (`lib/labs/`)

| # | Folder | Concept Practiced |
|---:|---|---|
| 01 | `01_counter_cubit_vs_bloc/` | When to pick **Cubit** (simple methods) vs **BLoC** (events + auditability) |
| 02 | `02_search_debounce/` | `rxdart` `debounceTime` + `switchMap` canceling stale requests |
| 03 | `03_infinite_pagination/` | `droppable()` guarding against duplicate scroll-triggered page fetches |
| 04 | `04_concurrency_transformers/` | Side-by-side playground for `concurrent`, `sequential`, `droppable`, and `restartable` |
| 05 | `05_form_validation_bloc/` | Reactive email/password validation & submission state machine |
| 06 | `06_optimistic_updates/` | Instant like toggle with simulated API failure rollback |
| 07 | `07_undo_redo_bloc/` | Immutable snapshot undo/redo history stacks (replay pattern) |
| 08 | `08_hydrated_pattern/` | JSON serialization, crash reset simulation & restore (`hydrated_bloc` contract) |
| 09 | `09_bloc_to_bloc_comms/` | Best-practice cross-feature sync via **Repository broadcast Stream** (no tight coupling) |
| 10 | `core/observer/` | Live in-app **`AppBlocObserver`** streaming `EVENT` / `CHANGE` / `TRANSITION` / `ERROR` |
| 11 | `11_sealed_states_dart3/` | Exhaustive Dart 3 `sealed class` states enforced at compile time |

## How to Run Locally

```bash
flutter pub get
flutter analyze --fatal-infos
flutter test
flutter run
```
