# Project Instructions: inertia-ripple

This project is a custom Inertia.js adapter for **Ripple-TS**, a Virtual DOM-less UI framework that uses **TSRX** syntax. It bridges the Inertia.js core with Ripple's reactive system to enable building single-page applications with server-side routing.

## Project Overview

- **Purpose:** Provide a seamless integration between Inertia.js and Ripple-TS.
- **Core Technologies:**
  - [Ripple-TS](https://github.com/trueadm/ripple): A performance-focused, compiler-driven UI framework.
  - [Inertia.js Core](https://inertiajs.com/): The framework-agnostic core for building classic SPAs.
  - [TSRX](https://tsrx.dev/): A TypeScript superset for authoring Ripple components.
  - [Vite](https://vitejs.dev/): Used for building the library and development tooling.
- **Architecture:** 
  - Central reactive store (`src/store.ts`) using Ripple's `track()` primitive.
  - Root `App` component that dynamically renders pages based on store updates.
  - Surgical DOM updates triggered by Inertia's `swapComponent` callback.

## Building and Running

### Development Commands
- `npm run dev`: Starts the Vite development server.
- `npm run build`: Bundles the library into `dist/` (ESM and UMD) and generates type declarations.
- `npm test`: Runs the test suite using Vitest and Happy DOM.
- `npm run lint`: Performs type-checking via `tsc`.

### Testing Strategy
- **Unit Tests:** Located in `tests/`, covering core components (`Link`, `App`, `Head`) and hooks (`useForm`, `usePage`).
- **Environment:** Vitest with `happy-dom` for DOM-related tests.
- **Mocks:** `@inertiajs/core` is mocked to verify router interactions.

## Development Conventions

- **File Extensions:** 
  - `.tsrx`: For components containing TSRX markup.
  - `.ts`: For logic-only files (stores, utilities).
- **Component Declaration:** Use the `component` keyword (e.g., `export component MyComponent() { ... }`).
- **Reactivity:** 
  - Use `track()` for reactive state.
  - Prefer lazy destructuring: `let &[state] = track({ ... })`.
- **Styling:** Ripple supports scoped `<style>` blocks within `.tsrx` files.
- **Inertia Parity:** Follow conventions established by official adapters (React/Vue) for naming and behavior of hooks like `useForm` and `usePage`.

## Key Files

- `src/index.tsrx`: Main library entry point.
- `src/createInertiaApp.ts`: App initialization and router setup logic.
- `src/App.tsrx`: The root component that renders active pages.
- `src/Link.tsrx`: Click-intercepting navigation component.
- `src/Head.tsrx`: Document head/meta-tag management.
- `src/useForm.tsrx`: Reactive form helper.
- `src/store.ts`: The central reactive state for the current page.
