import { track } from 'ripple'

/**
 * Interface representing the internal state of the Inertia app.
 */
export interface PageState {
  component: any
  props: any
  key?: string | number
}

/**
 * The global reactive store for the current Inertia page.
 * Ripple's `track()` provides fine-grained reactivity.
 * The `&[]` syntax is Ripple's lazy destructuring for reactive variables.
 */
export let &[pageState] = track<PageState>({
  component: null,
  props: {},
  key: undefined,
})

/**
 * Helper to update the global page state.
 * This will be called by Inertia's router during navigation.
 */
export function setPageState(newState: PageState) {
  pageState.component = newState.component
  pageState.props = newState.props
  pageState.key = newState.key
}
