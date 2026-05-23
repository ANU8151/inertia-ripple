import { track, effect, untrack, RippleObject } from 'ripple'
import { router } from '@inertiajs/core'

/**
 * useRemember hook for preserving local component state in Inertia.js.
 */
export function useRemember<T>(initialState: T, key?: string): [T, (value: T | ((prev: T) => T)) => void] {
  const resolvedKey = key || 'default'

  // Restore state from Inertia core cache
  const restored = router.restore(resolvedKey) as T
  const valueToTrack = restored !== undefined ? restored : initialState

  // Wrap objects/arrays in RippleObject for property reactivity
  const isObject = typeof valueToTrack === 'object' && valueToTrack !== null
  const reactiveValue = isObject ? new RippleObject(valueToTrack as any) : valueToTrack

  let &[state]: any = track(reactiveValue)

  // Automatically save state whenever it changes
  effect(() => {
    if (isObject) {
      Object.keys(reactiveValue as object).forEach(k => {
        (state as any)[k]
      })
    } else {
      state
    }
    untrack(() => {
      router.remember(state, resolvedKey)
    })
  })

  const setState = (newValue: any) => {
    if (typeof newValue === 'function') {
      if (isObject) {
        Object.assign(state, newValue(state))
      } else {
        state = newValue(state)
      }
    } else {
      if (isObject && typeof newValue === 'object' && newValue !== null) {
        Object.assign(state, newValue)
      } else {
        state = newValue
      }
    }
  }

  // Create array-like object with getter for index 0 to preserve reactivity
  const result = [] as any
  Object.defineProperty(result, '0', {
    get() {
      return state
    },
    set(v) {
      setState(v)
    },
    configurable: true,
    enumerable: true,
  })
  result[1] = setState

  return result
}
