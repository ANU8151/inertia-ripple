# inertia-ripple

**Inertia.js adapter for Ripple-TS.**  
Build high-performance, single-page apps (SPAs) using classic server-side routing combined with Ripple-TS's Virtual DOM-less architecture and TSRX syntax.

[![npm version](https://img.shields.io/npm/v/inertia-ripple.svg)](https://www.npmjs.com/package/inertia-ripple)
[![license](https://img.shields.io/npm/l/inertia-ripple.svg)](https://github.com/your-repo/inertia-ripple/blob/main/LICENSE)

---

## Features

- ⚡ **Surgical DOM Updates**: Leverages Ripple's performance-focused Virtual DOM-less engine.
- 🧩 **TSRX Native**: First-class support for `.tsrx` component syntax.
- 🔗 **Smart Navigation**: Click-intercepting `Link` component ignoring middle clicks, modified keys (`Ctrl`, `Cmd`), and custom targets.
- 📝 **Reactive Forms**: Form helper hook (`useForm`) with automatic reactive `isDirty` tracking, cancellations, defaults, and error states.
- 🧠 **Local State Caching**: Cache local component state reactively using `useRemember`.
- 🏷️ **Dynamic Head Management**: Clean metadata control utilizing the `<Head>` component without global conflicts.
- 🩺 **Strict Typing**: Full TypeScript declarations generated natively.

---

## Installation

Install the adapter along with its peer dependencies:

```bash
npm install inertia-ripple @inertiajs/core ripple
```

---

## Quick Start

### 1. Client-side Bootstrapping

Configure your application entry point (e.g., `src/main.ts`):

```typescript
import { createInertiaApp } from 'inertia-ripple'
import { mount } from 'ripple'

createInertiaApp({
  resolve: name => import(`./Pages/${name}.tsrx`).then(module => module.default),
  setup({ el, App, props }) {
    mount(App, { target: el, props })
  },
})
```

### 2. Vite Configuration

Ensure your `vite.config.ts` includes the Ripple plugin:

```typescript
import { defineConfig } from 'vite'
import ripple from '@ripple-ts/vite-plugin'

export default defineConfig({
  plugins: [ripple()],
})
```

---

## Core Components

### Link Component

The `Link` component intercepts clicks to perform single-page navigations without full page reloads.

```typescript
import { Link } from 'inertia-ripple'

export component Navigation() {
  <nav class="sidebar">
    <Link href="/" class="nav-link">Home</Link>
    
    <!-- Render as a button with a POST request -->
    <Link href="/logout" method="post" as="button" type="button" class="btn">
      Logout
    </Link>
  </nav>
}
```

> [!NOTE]
> The `Link` component automatically ignores clicks with modifier keys (e.g., `Cmd + Click`), middle-button clicks, and targets other than `_self` (e.g., `target="_blank"`), letting the browser handle them naturally.

### Head Component

Use the `Head` component to reactively update document meta tags like `<title>`, `<meta>`, and `<link>`:

```typescript
import { Head } from 'inertia-ripple'

export component Dashboard() {
  <Head>
    <title>User Dashboard - MyApp</title>
    <meta name="description" content="Manage your application data" />
  </Head>

  <main>
    <h1>Dashboard</h1>
  </main>
}
```

---

## Reactivity Hooks

> [!IMPORTANT]
> Because Ripple-TS uses compiler-driven reactivity, always prefix destructured variables from these hooks with `&` (lazy destructuring) to keep properties reactive inside components.

### Page State (`usePage`)

Access the current page's props, url, component, and version reactively.

```typescript
import { usePage } from 'inertia-ripple'

export component UserProfile() {
  // Use &{} object lazy destructuring
  let &{ props, url } = usePage()

  <div>
    <h1>Welcome back, {props.auth.user.name}</h1>
    <p>Current page: {url}</p>
  </div>
}
```

### Form State Manager (`useForm`)

A reactive helper to manage form data, submissions, progress, validation errors, and dirty state.

```typescript
import { useForm } from 'inertia-ripple'

export component RegisterForm() {
  // form details are wrapped in a reactive RippleObject proxy
  const { form, post, reset, cancel } = useForm({
    username: '',
    email: '',
  })

  const submit = (e: Event) => {
    e.preventDefault()
    post('/register', {
      onSuccess: () => reset(),
    })
  }

  <form onSubmit={submit}>
    <input 
      value={form.username} 
      onInput={(e: any) => form.username = e.target.value} 
    />
    if (form.errors.username) {
      <span class="error">{form.errors.username}</span>
    }

    <button type="submit" disabled={form.processing}>
      {form.processing ? 'Registering...' : 'Register'}
    </button>
    
    if (form.processing) {
      <button type="button" onClick={cancel}>Cancel</button>
    }
  </form>
}
```

`useForm` API features:
- `form.isDirty`: Automatically evaluates to `true` if any field changes from its default values.
- `data()`: Extracts a snapshot of only the form fields, excluding Inertia helpers.
- `defaults(keyOrData?, value?)`: Dynamically sets default values to verify `isDirty` against.
- `cancel()`: Cancels the active Inertia visit request.
- `reset(...fields?)`: Resets specified fields (or all fields) back to defaults.
- `setError(keyOrErrors, value?)` / `clearErrors(...fields?)`: Manage validation error messages.

### State Caching (`useRemember`)

Preserve local component state (like scroll offsets, text inputs, etc.) in the history cache, restoring it automatically on back/forward navigations.

```typescript
import { useRemember } from 'inertia-ripple'

export component SearchFilter() {
  // Use &[] array lazy destructuring
  let &[query, setQuery] = useRemember('', 'search-query')

  <div>
    <input 
      type="search" 
      value={query} 
      onInput={(e: any) => setQuery(e.target.value)} 
      placeholder="Search items..."
    />
  </div>
}
```

---

## Development

```bash
# Verify TypeScript compile check
npm run typecheck

# Run unit tests
npm test

# Build production bundles (ESM/UMD) and type declarations
npm run build
```

## License

[MIT](LICENSE)
