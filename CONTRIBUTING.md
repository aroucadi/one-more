# Contributing to ONE MORE

Thank you for your interest in contributing to **ONE MORE**! We welcome community contributions to code, documentation, bug fixes, and translations.

## Licensing Agreement for Contributions
By submitting a pull request, you agree that your code contributions will be licensed under the **PolyForm Noncommercial License 1.0.0** and that any creative assets (art, stories, audio) will be licensed under **CC BY-NC-SA 4.0**. You also grant the project maintainer the non-exclusive right to relicense or distribute your contribution as part of the official project.

## Development Principles
1. **Offline & Privacy First**: Core logging and habit tracking must function 100% locally without cloud network requests.
2. **Dual-Mode Architecture**: Data operations must flow through the abstract Store interface (`local` IndexedDB/localStorage or `firebase` Firestore).
3. **Pure TypeScript Game Logic**: All game state transitions (XP calculations, streak logic, chapter unlocking) must reside in pure TypeScript functions with unit test coverage.
4. **Visual Simplicity**: Manga-aesthetic interfaces where no single action or screen requires a paragraph to understand.

## Local Setup
```bash
# Clone the repository
git clone https://github.com/aroucadi/one-more.git
cd one-more

# Install dependencies
npm ci

# Start local development server (Local mode by default)
npm run dev

# Run unit tests
npm test
```

## Pull Request Guidelines
- Branch naming: `feature/<name>`, `fix/<name>`, or `docs/<name>`
- Ensure all tests pass (`npm test`) and lint checks succeed (`npm run lint`).
- Include test coverage for any new game rules, habit math, or offline storage logic.
- Keep PRs focused on a single responsibility.
