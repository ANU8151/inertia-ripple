import { describe, it, expect, beforeEach } from 'vitest'
import { mount, flushSync } from 'ripple'
import { usePage } from '../src/usePage.tsrx'
import { setPageState } from '../src/store'

component UniquePageTestWrapper(props: any) {
  const { onReady } = props
  const pageInstance = usePage()
  onReady(pageInstance)
  <div>{pageInstance.props.user || ""}</div>
}

describe('usePage', () => {
  let container: HTMLElement

  beforeEach(() => {
    container = document.createElement('div')
    document.body.appendChild(container)
  })

  it('reflects updates to the global page state', async () => {
    setPageState({
      component: 'ProfilePage',
      props: { user: 'Initial' } as any,
      url: '/profile',
      version: '1.0'
    })

    let page: any

    mount(UniquePageTestWrapper, {
      target: container,
      props: { onReady: (p: any) => page = p }
    })
    flushSync()

    expect(page.props.user).toBe('Initial')
    expect(container.textContent).toBe('Initial')

    setPageState({
      component: 'ProfilePage',
      props: { user: 'John' } as any,
      url: '/profile',
      version: '1.0'
    })

    flushSync()

    expect(page.props.user).toBe('John')
    expect(container.textContent).toBe('John')
  })
})
