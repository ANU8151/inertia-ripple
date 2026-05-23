import { describe, it, expect, beforeEach, afterEach } from 'vitest'
import { mount } from 'ripple'
import { App } from '../src/App.tsrx'
import { setPageState } from '../src/store'

component SamplePage() {
  <div>"Rendered dynamically via Inertia"</div>
}

describe('App Component', () => {
  let container: HTMLElement

  beforeEach(() => {
    container = document.createElement('div')
    document.body.appendChild(container)
  })

  afterEach(() => {
    document.body.innerHTML = ''
  })

  it('renders the resolved dynamic page dynamically', () => {
    setPageState({
      component: SamplePage,
      props: {} as any,
      url: '/home',
      version: '1.0'
    })

    mount(App, { target: container })

    expect(container.textContent).toContain('Rendered dynamically via Inertia')
  })
})
