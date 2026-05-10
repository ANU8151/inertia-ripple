import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { router } from '@inertiajs/core'
import { mount, unmount } from 'ripple'
import { App } from '../src/App.tsrx'
import { setPageState, pageState } from '../src/store'
import { createInertiaApp } from '../src/createInertiaApp'

vi.mock('@inertiajs/core', () => ({
  router: {
    init: vi.fn(),
  },
}))

describe('App Component and Reactivity', () => {
  let container: HTMLDivElement

  beforeEach(() => {
    vi.clearAllMocks()
    container = document.createElement('div')
    container.id = 'app'
    document.body.appendChild(container)
  })

  afterEach(() => {
    unmount(container)
    document.body.innerHTML = ''
    // Reset state
    setPageState({ component: null, props: {}, key: undefined })
  })

  it('renders the component dynamically based on pageState', async () => {
    const Welcome = (props: { name: string }) => <div id="welcome">Hello {props.name}</div>
    
    // Seed initial state
    setPageState({
      component: Welcome,
      props: { name: 'Alice' },
    })

    mount(container, <App />)

    expect(container.querySelector('#welcome')?.textContent).toBe('Hello Alice')

    // Update state to trigger surgical re-render via track()
    setPageState({
      component: Welcome,
      props: { name: 'Bob' },
    })

    // Wait a tick for Ripple to flush DOM updates
    await Promise.resolve()
    
    expect(container.querySelector('#welcome')?.textContent).toBe('Hello Bob')
  })
})

describe('createInertiaApp', () => {
  let container: HTMLDivElement

  beforeEach(() => {
    vi.clearAllMocks()
    container = document.createElement('div')
    container.id = 'app'
    container.dataset.page = JSON.stringify({
      component: 'Index',
      props: { initial: true },
      url: '/',
      version: '1'
    })
    document.body.appendChild(container)
  })

  afterEach(() => {
    document.body.innerHTML = ''
  })

  it('bootstraps the Inertia application and sets initial state', async () => {
    const resolve = vi.fn().mockResolvedValue(() => <div id="resolved">Page</div>)
    const setup = vi.fn(async ({ el, App }) => {
      mount(el, <App />)
    })

    await createInertiaApp({ resolve, setup })

    expect(resolve).toHaveBeenCalledWith('Index')
    expect(router.init).toHaveBeenCalledTimes(1)
    
    // Check if store was seeded
    expect(pageState.props).toEqual({ initial: true })
    
    // Check if setup mounted the app
    expect(container.querySelector('#resolved')).not.toBeNull()
  })

  it('updates reactive store when swapComponent is called by router', async () => {
    const resolve = vi.fn()
    const setup = vi.fn()

    await createInertiaApp({ resolve, setup })

    // Extract the swapComponent function that we registered
    const initArgs = vi.mocked(router.init).mock.calls[0][0]
    const swapComponent = initArgs.swapComponent

    // Simulate router navigation
    const NewPage = () => <div id="new">New Page</div>
    await swapComponent({
      component: NewPage,
      page: { props: { newProp: 'test' } },
      preserveState: false,
    })

    // Store must be updated
    expect(pageState.component).toBe(NewPage)
    expect(pageState.props).toEqual({ newProp: 'test' })
    expect(pageState.key).toBeDefined()
  })
})
