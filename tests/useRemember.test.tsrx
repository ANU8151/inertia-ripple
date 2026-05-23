import { describe, it, expect, vi, beforeEach } from 'vitest'
import { router } from '@inertiajs/core'
import { mount, flushSync } from 'ripple'
import { useRemember } from '../src/useRemember.tsrx'

// Mock the Inertia core
vi.mock('@inertiajs/core', () => ({
  router: {
    restore: vi.fn(),
    remember: vi.fn(),
  },
}))

component RememberTestWrapper(props: any) {
  const { onReady, initial, cacheKey } = props
  let &[state, setState] = useRemember(initial, cacheKey)
  onReady({
    get state() { return state },
    setState
  })
  <div id="state-val">{state}</div>
}

describe('useRemember', () => {
  let container: HTMLElement

  beforeEach(() => {
    vi.clearAllMocks()
    container = document.createElement('div')
    document.body.appendChild(container)
  })

  it('restores the initial state when no cache is present', () => {
    vi.mocked(router.restore).mockReturnValue(undefined)

    let api: any
    mount(RememberTestWrapper, {
      target: container,
      props: {
        initial: 'initial-value',
        cacheKey: 'test-key',
        onReady: (a: any) => api = a,
      },
    })
    flushSync()

    expect(api.state).toBe('initial-value')
    expect(router.restore).toHaveBeenCalledWith('test-key')
  })

  it('restores cached state if it exists', () => {
    vi.mocked(router.restore).mockReturnValue('cached-value')

    let api: any
    mount(RememberTestWrapper, {
      target: container,
      props: {
        initial: 'initial-value',
        cacheKey: 'test-key',
        onReady: (a: any) => api = a,
      },
    })
    flushSync()

    expect(api.state).toBe('cached-value')
  })

  it('saves state reactively using router.remember', () => {
    vi.mocked(router.restore).mockReturnValue('first')

    let api: any
    mount(RememberTestWrapper, {
      target: container,
      props: {
        initial: 'first',
        cacheKey: 'test-key',
        onReady: (a: any) => api = a,
      },
    })
    flushSync()

    expect(api.state).toBe('first')
    expect(container.querySelector('#state-val')?.textContent).toBe('first')

    // Modify state
    api.setState('second')
    flushSync()

    expect(api.state).toBe('second')
    expect(container.querySelector('#state-val')?.textContent).toBe('second')
    expect(router.remember).toHaveBeenCalledWith('second', 'test-key')
  })
})
