import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { router } from '@inertiajs/core'
import { mount, unmount } from 'ripple'
import { Link } from '../src/Link.tsrx'

vi.mock('@inertiajs/core', () => ({
  router: {
    visit: vi.fn(),
  },
}))

describe('Link Component', () => {
  let container: HTMLElement

  beforeEach(() => {
    vi.clearAllMocks()
    container = document.createElement('div')
    document.body.appendChild(container)
  })

  afterEach(() => {
    unmount(container)
    document.body.innerHTML = ''
  })

  it('intercepts clicks and visits via router', () => {
    mount(container, <Link href="/test">Test</Link>)
    const a = container.querySelector('a')!
    
    const event = new MouseEvent('click', { bubbles: true, cancelable: true, button: 0 })
    a.dispatchEvent(event)

    expect(event.defaultPrevented).toBe(true)
    expect(router.visit).toHaveBeenCalledWith('/test', expect.any(Object))
  })

  it('allows modifier keys to pass through', () => {
    mount(container, <Link href="/test">Test</Link>)
    const a = container.querySelector('a')!
    
    const event = new MouseEvent('click', { bubbles: true, cancelable: true, button: 0, ctrlKey: true })
    a.dispatchEvent(event)

    expect(event.defaultPrevented).toBe(false)
    expect(router.visit).not.toHaveBeenCalled()
  })

  it('renders custom tags via "as" prop', () => {
    mount(container, <Link href="/test" as="button">Button Link</Link>)
    const button = container.querySelector('button')
    expect(button).not.toBeNull()
    
    button!.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true, button: 0 }))
    expect(router.visit).toHaveBeenCalledWith('/test', expect.any(Object))
  })
})
