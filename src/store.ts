import { track } from 'ripple'
import { Page } from '@inertiajs/core'

export interface PageState {
  component: any
  props: Page['props']
  key?: string | number
}

// Global reactive state for the Inertia page
export let &[pageState] = track<PageState>({
  component: null,
  props: {},
  key: undefined,
})

/**
 * Updates the global page state.
 */
export function setPageState(newState: PageState) {
  pageState.component = newState.component
  pageState.props = newState.props
  pageState.key = newState.key
}
