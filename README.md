# inertia-ripple

**Inertia.js adapter for Ripple-TS.**  
Build high-performance, single-page apps using the classic server-side routing you love, combined with Ripple-TS's Virtual DOM-less architecture and TSRX syntax.

[![npm version](https://img.shields.io/npm/v/inertia-ripple.svg)](https://www.npmjs.com/package/inertia-ripple)
[![license](https://img.shields.io/npm/l/inertia-ripple.svg)](https://github.com/your-repo/inertia-ripple/blob/main/LICENSE)

---

## Features

- ⚡ **High Performance**: Leverages Ripple's surgical DOM updates.
- 🧩 **TSRX Support**: First-class support for `.tsrx` component syntax.
- 🔗 **Smart Routing**: Built-in `Link` component with click-interception.
- 📝 **Reactive Forms**: Powerful `useForm` hook for state management and validation.
- 🩺 **Fully Typed**: Written in TypeScript for a robust developer experience.

## Installation

Install the adapter along with its peer dependencies:

```bash
npm install inertia-ripple @inertiajs/core ripple
```

## Quick Start

### 1. Client-side Setup

Configure your main entry point (e.g., `main.ts`):

```typescript
import { createInertiaApp } from 'inertia-ripple'
import { mount } from 'ripple'

createInertiaApp({
  resolve: name => import(`./Pages/${name}.tsrx`).then(module => module.default),
  setup({ el, App, props }) {
    mount(el, <App {...props} />)
  },
})
```

### 2. Vite Configuration

Ensure your `vite.config.ts` is set up to handle Ripple and TSRX:

```typescript
import { defineConfig } from 'vite'
import ripple from 'vite-plugin-ripple'

export default defineConfig({
  plugins: [ripple()],
})
```

---

## Usage

### The Link Component

The `Link` component intercepts clicks to perform Inertia visits without full page reloads.

```typescript
import { Link } from 'inertia-ripple'

export component Header() {
  <nav>
    <Link href="/" class="nav-link">Home</Link>
    
    <!-- Render as a different element -->
    <Link href="/logout" method="post" as="button" type="button">
      Logout
    </Link>
  </nav>
}
```

### Accessing Page Data (`usePage`)

Access the current page's props and state reactively:

```typescript
import { usePage } from 'inertia-ripple'

export component UserProfile() {
  const { props } = usePage()

  <div>
    <h1>Welcome, {props.auth.user.name}</h1>
  </div>
}
```

### Forms (`useForm`)

The `useForm` hook provides a reactive object to manage form state, processing, and validation errors.

```typescript
import { useForm } from 'inertia-ripple'

export component CreateUser() {
  const { form, post, reset } = useForm({
    name: '',
    email: '',
  })

  const submit = (e) => {
    e.preventDefault()
    post('/users', {
      onSuccess: () => reset(),
    })
  }

  <form onSubmit={submit}>
    <input 
      value={form.name} 
      onInput={(e) => form.name = e.target.value} 
    />
    if (form.errors.name) {
      <span class="error">{form.errors.name}</span>
    }

    <button type="submit" disabled={form.processing}>
      {form.processing ? 'Saving...' : 'Create User'}
    </button>
  </form>
}
```

---

## API Reference

### `createInertiaApp(options)`
- `id`: The ID of the root HTML element (default: `app`).
- `resolve`: A callback to resolve page components.
- `setup`: A callback to mount the Ripple application.

### `Link` Props
Extends standard Inertia `VisitOptions`.
- `as`: The element type to render (default: `a`).
- `href`: The URL to navigate to.
- `method`: The HTTP method (default: `get`).
- `preserveState`: Preserve the current component state.
- `preserveScroll`: Preserve the current scroll position.

### `useForm(initialData)`
Returns an object containing:
- `form`: The reactive data object (includes `errors`, `processing`, etc.).
- `post`, `put`, `patch`, `delete`, `get`: Submission methods.
- `reset()`: Reset form to initial values.
- `setError(field, message)`: Manually set validation errors.

---

## Development

```bash
# Build the library
npm run build

# Run tests
npm test

# Linting
npm run lint
```

## License

[MIT](LICENSE)
