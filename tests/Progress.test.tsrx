import { describe, it, expect, vi, beforeEach } from 'vitest'
import { createInertiaApp } from '../src/createInertiaApp.tsrx'

// Mock core router and setupProgress
vi.mock('@inertiajs/core', async (importOriginal) => {
  const actual = (await importOriginal()) as any
  return {
    ...actual,
    router: {
      ...actual.router,
      init: vi.fn(),
    },
    setupProgress: vi.fn(),
  }
})

// Satisfy TSRX
component Dummy() { <div /> }

describe('Progress Integration', () => {
  beforeEach(() => {
    vi.clearAllMocks()
    document.body.innerHTML = '<div id="app" data-page="{}"></div>'
  })

  it('initializes progress bar', async () => {
    const { setupProgress } = await import('@inertiajs/core')
    
    await createInertiaApp({
      resolve: () => ({ component: 'test' }),
      setup: () => {},
    })

    expect(setupProgress).toHaveBeenCalled()
  })
})
