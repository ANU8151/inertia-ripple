import { test, expect, vi, beforeEach, afterEach } from 'vitest'
import { router } from '@inertiajs/core'
import { mount, flushSync } from 'ripple'
import { Link } from '../src/Link.tsrx'

vi.mock('@inertiajs/core', () => ({
  router: {
    visit: vi.fn(),
  },
}))

let preventDefaultListener: (e: Event) => void

beforeEach(() => {
  preventDefaultListener = (e: Event) => {
    e.preventDefault()
  }
  document.addEventListener('click', preventDefaultListener)
})

afterEach(() => {
  document.removeEventListener('click', preventDefaultListener)
})

component LinkTestWrapper(props: any) {
  const { href = "/about", target = "_self", onClick, children = "About Us" } = props
  <Link href={href} target={target} onClick={onClick} class="nav-link">
    {children}
  </Link>
}

test('renders anchor element with standard html attributes', () => {
  const container = document.createElement('div')
  document.body.appendChild(container)

  mount(LinkTestWrapper, { target: container })
  flushSync()

  const anchor = container.querySelector('a')
  expect(anchor).not.toBeNull()
  expect(anchor?.getAttribute('href')).toBe('/about')
  expect(anchor?.getAttribute('class')).toBe('nav-link')
  expect(anchor?.textContent).toBe('About Us')

  container.remove()
})

test('standard left click intercepts and calls router.visit', () => {
  const container = document.createElement('div')
  document.body.appendChild(container)
  vi.mocked(router.visit).mockClear()

  mount(LinkTestWrapper, { target: container, props: { href: '/dashboard' } })
  flushSync()

  const anchor = container.querySelector('a')
  expect(anchor).not.toBeNull()

  const event = new MouseEvent('click', {
    bubbles: true,
    cancelable: true,
    button: 0,
  })
  anchor?.dispatchEvent(event)
  flushSync()

  expect(router.visit).toHaveBeenCalledWith('/dashboard', expect.objectContaining({
    method: 'get'
  }))

  container.remove()
})

test('click with modifier key (metaKey) does not call router.visit', () => {
  const container = document.createElement('div')
  document.body.appendChild(container)
  vi.mocked(router.visit).mockClear()

  mount(LinkTestWrapper, { target: container, props: { href: '/dashboard' } })
  flushSync()

  const anchor = container.querySelector('a')
  expect(anchor).not.toBeNull()

  const event = new MouseEvent('click', {
    bubbles: true,
    cancelable: true,
    button: 0,
    metaKey: true
  })
  anchor?.dispatchEvent(event)
  flushSync()

  expect(router.visit).not.toHaveBeenCalled()

  container.remove()
})

test('click with right or middle button does not call router.visit', () => {
  const container = document.createElement('div')
  document.body.appendChild(container)
  vi.mocked(router.visit).mockClear()

  mount(LinkTestWrapper, { target: container, props: { href: '/dashboard' } })
  flushSync()

  const anchor = container.querySelector('a')
  expect(anchor).not.toBeNull()

  const event = new MouseEvent('click', {
    bubbles: true,
    cancelable: true,
    button: 1 // Middle click
  })
  anchor?.dispatchEvent(event)
  flushSync()

  expect(router.visit).not.toHaveBeenCalled()

  container.remove()
})

test('click with target="_blank" does not call router.visit', () => {
  const container = document.createElement('div')
  document.body.appendChild(container)
  vi.mocked(router.visit).mockClear()

  mount(LinkTestWrapper, { target: container, props: { href: '/dashboard', target: '_blank' } })
  flushSync()

  const anchor = container.querySelector('a')
  expect(anchor).not.toBeNull()

  const event = new MouseEvent('click', {
    bubbles: true,
    cancelable: true,
    button: 0
  })
  anchor?.dispatchEvent(event)
  flushSync()

  expect(router.visit).not.toHaveBeenCalled()

  container.remove()
})

test('click when default is already prevented does not call router.visit', () => {
  const container = document.createElement('div')
  document.body.appendChild(container)
  vi.mocked(router.visit).mockClear()

  mount(LinkTestWrapper, {
    target: container,
    props: {
      href: '/dashboard',
      onClick: (e: MouseEvent) => {
        e.preventDefault()
      }
    }
  })
  flushSync()

  const anchor = container.querySelector('a')
  expect(anchor).not.toBeNull()

  const event = new MouseEvent('click', {
    bubbles: true,
    cancelable: true,
    button: 0
  })
  anchor?.dispatchEvent(event)
  flushSync()

  expect(router.visit).not.toHaveBeenCalled()

  container.remove()
})
