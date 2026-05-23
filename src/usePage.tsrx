import { track, effect } from 'ripple'
import { pageState, subscribe } from './store'

/**
 * usePage helper in Ripple-TS.
 */
export function usePage() {
  let &[counter] = track(0)

  effect(() => {
    const unsubscribe = subscribe(() => {
      counter += 1
    })
    return () => {
      unsubscribe()
    }
  })

  return {
    get component() {
      counter
      return pageState.component
    },
    get props() {
      counter
      return pageState.props
    },
    get url() {
      counter
      return pageState.url
    },
    get version() {
      counter
      return pageState.version
    },
    get key() {
      counter
      return pageState.key
    },
    reload: () => {
      // reload logic
    }
  }
}
