import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest'
import { router } from '@inertiajs/core'
import { mount, flushSync } from 'ripple'
import { useForm } from '../src/useForm.tsrx'

// Mock the Inertia core
vi.mock('@inertiajs/core', () => ({
  router: {
    visit: vi.fn(),
  },
  setupProgress: vi.fn(),
}))

// Rule 1: Components must be top-level
// No inline types in params to avoid parser issues
component FormTestWrapper(props: any) {
  const { onReady } = props
  const formInstance = useForm({ name: 'Ripple', count: 0 })
  onReady(formInstance)
  <div />
}

describe('useForm', () => {
  let container: HTMLElement

  beforeEach(() => {
    vi.clearAllMocks()
    vi.useFakeTimers()
    container = document.createElement('div')
    document.body.appendChild(container)
  })

  afterEach(() => {
    document.body.innerHTML = ''
  })

  it('initializes and triggers router.visit within component context', async () => {
    let form: any
    
    mount(FormTestWrapper, { 
      target: container, 
      props: { onReady: (f: any) => form = f } 
    })

    expect(form.form.name).toBe('Ripple')
    expect(form.form.processing).toBe(false)

    form.post('/users')

    expect(router.visit).toHaveBeenCalledWith('/users', expect.objectContaining({
      method: 'post',
      data: { name: 'Ripple', count: 0 }
    }))

    const visitOptions = vi.mocked(router.visit).mock.calls[0][1] as any
    
    visitOptions.onStart()
    expect(form.form.processing).toBe(true)

    visitOptions.onSuccess({})
    expect(form.form.processing).toBe(false)
    expect(form.form.wasSuccessful).toBe(true)
  })

  it('can reset data to initial values', async () => {
    let form: any
    mount(FormTestWrapper, { 
      target: container, 
      props: { onReady: (f: any) => form = f } 
    })

    form.form.count = 10
    expect(form.form.count).toBe(10)

    form.reset()
    expect(form.form.count).toBe(0)
  })

  it('tracks isDirty reactively', async () => {
    let form: any
    mount(FormTestWrapper, { 
      target: container, 
      props: { onReady: (f: any) => form = f } 
    })
    flushSync()

    expect(form.form.isDirty).toBe(false)

    // Modify field
    form.form.name = 'New Name'
    flushSync()
    expect(form.form.isDirty).toBe(true)

    // Revert field
    form.form.name = 'Ripple'
    flushSync()
    expect(form.form.isDirty).toBe(false)

    // Modify field again
    form.form.count = 5
    flushSync()
    expect(form.form.isDirty).toBe(true)

    // Reset form
    form.reset()
    flushSync()
    expect(form.form.isDirty).toBe(false)
  })

  it('can extract data fields with data()', async () => {
    let form: any
    mount(FormTestWrapper, { 
      target: container, 
      props: { onReady: (f: any) => form = f } 
    })
    flushSync()

    expect(form.data()).toEqual({ name: 'Ripple', count: 0 })

    form.form.name = 'Changed'
    form.form.count = 2
    flushSync()

    expect(form.data()).toEqual({ name: 'Changed', count: 2 })
  })

  it('cancels active requests using cancel()', async () => {
    let form: any
    mount(FormTestWrapper, { 
      target: container, 
      props: { onReady: (f: any) => form = f } 
    })
    flushSync()

    form.post('/submit')
    
    const visitOptions = vi.mocked(router.visit).mock.calls[0][1] as any
    const mockCancel = vi.fn()
    
    // Simulate Inertia passing the cancel token callback
    visitOptions.onCancelToken({ cancel: mockCancel })

    // Cancel form
    form.cancel()
    expect(mockCancel).toHaveBeenCalled()
  })

  it('manages defaults using defaults()', async () => {
    let form: any
    mount(FormTestWrapper, { 
      target: container, 
      props: { onReady: (f: any) => form = f } 
    })
    flushSync()

    form.form.name = 'Updated'
    flushSync()
    expect(form.form.isDirty).toBe(true)

    // Update defaults to current values
    form.defaults()
    flushSync()
    expect(form.form.isDirty).toBe(false)

    // Update defaults using key/value
    form.form.count = 10
    flushSync()
    expect(form.form.isDirty).toBe(true)

    form.defaults('count', 10)
    flushSync()
    expect(form.form.isDirty).toBe(false)

    // Update defaults using an object
    form.form.name = 'Brand New'
    form.form.count = 20
    flushSync()
    expect(form.form.isDirty).toBe(true)

    form.defaults({ name: 'Brand New', count: 20 })
    flushSync()
    expect(form.form.isDirty).toBe(false)
  })
})
