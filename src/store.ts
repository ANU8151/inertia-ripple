import { PageState } from './types'

export interface ExtendedPageState extends PageState {
  url: string
  version: string
}

export const pageState: ExtendedPageState = {
  component: null,
  props: {} as any,
  key: undefined,
  url: '',
  version: '',
}

type Listener = () => void
const listeners = new Set<Listener>()

/**
 * Subscribe to page state updates.
 * Returns an unsubscribe function.
 */
export function subscribe(listener: Listener): () => void {
  listeners.add(listener)
  return () => {
    listeners.delete(listener)
  }
}

/**
 * Updates the global page state and notifies subscribers.
 */
export function setPageState(newState: Partial<ExtendedPageState>): void {
  if (newState.component !== undefined) pageState.component = newState.component
  if (newState.props !== undefined) pageState.props = newState.props
  if (newState.key !== undefined) pageState.key = newState.key
  if (newState.url !== undefined) pageState.url = newState.url
  if (newState.version !== undefined) pageState.version = newState.version

  listeners.forEach(listener => listener())
}
