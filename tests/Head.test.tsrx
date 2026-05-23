import { test, expect } from 'vitest'
import { mount, flushSync } from 'ripple'
import { Head } from '../src/Head.tsrx'

component HeadTestWrapper() {
  <Head>
    <title>"Surgical SPA"</title>
    <meta name="description" content="Inertia with Ripple-TS" />
  </Head>
}

test('injects and cleans document metadata dynamically', () => {
  const container = document.createElement('div')
  document.body.appendChild(container)

  const originalTitle = document.title
  document.title = "Default Title"

  const controller = mount(HeadTestWrapper, { target: container })
  flushSync()

  // სათაური უნდა შეიცვალოს
  expect(document.title).toBe('Surgical SPA')

  const meta = document.querySelector('meta[name="description"]')
  expect(meta).not.toBeNull()
  expect(meta?.getAttribute('content')).toBe('Inertia with Ripple-TS')

  // ვასუფთავებთ გარემოს
  controller()
  flushSync()
  container.remove()
  document.title = originalTitle
})
