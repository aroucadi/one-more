# Contributing to ONE MORE

Thank you for your interest in contributing to **ONE MORE**! We welcome community contributions to code, documentation, bug fixes, and translations.

## Licensing Agreement for Contributions
By submitting a pull request, you agree that your code contributions will be licensed under the **PolyForm Noncommercial License 1.0.0** and that any creative assets (art, stories, audio) will be licensed under **CC BY-NC-SA 4.0**. You also grant the project maintainer the non-exclusive right to relicense or distribute your contribution as part of the official project.

## Development Principles
1. **Offline & Privacy First**: Core logging and habit tracking must function 100% locally without cloud network requests.
2. **Hexagonal Port Architecture**: All persistence must flow through the abstract `TrainingStore` interface (`DriftStore` SQLite WAL / Wasm or `FirestoreStore`).
3. **Pure Dart Game Logic**: All game state transitions (XP calculations, streak logic, weekly monster damage, chapter unlocking) must reside in `packages/domain/` — a 100% pure Dart package with zero dependencies on Flutter UI, DOM, or Firebase.
4. **Visual Simplicity**: Manga-aesthetic interfaces where no single action or screen requires a paragraph to understand.

## Local Setup
```bash
# Clone the repository
git clone https://github.com/aroucadi/one-more.git
cd one-more

# Fetch Flutter dependencies
flutter pub get

# Run pure domain unit tests
cd packages/domain
dart test
cd ../..

# Start local development
flutter run -d chrome
```

## Pull Request Guidelines
- Branch naming: `feature/<name>`, `fix/<name>`, or `docs/<name>`
- Ensure domain tests pass (`dart test` in `packages/domain/`) and static analysis succeeds (`flutter analyze`).
- Include test coverage for any new game rules, habit math, or offline storage logic.
- Keep PRs focused on a single responsibility.
