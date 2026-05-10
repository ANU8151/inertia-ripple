import { pageState } from './store'

/**
 * Hook to access the current Inertia page data.
 */
export function usePage() {
  return pageState
}
