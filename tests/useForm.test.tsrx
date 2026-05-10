import { describe, it, expect, vi, beforeEach } from 'vitest'
import { router } from '@inertiajs/core'
import { useForm } from '../src/useForm.tsrx'

vi.mock('@inertiajs/core', () => ({
  router: {
    visit: vi.fn(),
  },
}))

describe('useForm', () => {
  beforeEach(() => {
    vi.clearAllMocks()
  })

  it('initializes with correct data and state', () => {
    const { form } = useForm({ email: 'test@example.com' })
    expect(form.email).toBe('test@example.com')
    expect(form.processing).toBe(false)
    expect(form.hasErrors).toBe(false)
  })

  it('triggers router.visit and updates processing state', async () => {
    const { post, form } = useForm({ name: 'Ripple' })
    
    post('/users')

    // Capture the visit options to simulate callbacks
    const visitOptions = vi.mocked(router.visit).mock.calls[0][1] as any
    
    expect(router.visit).toHaveBeenCalledWith('/users', expect.objectContaining({
      method: 'post',
      data: { name: 'Ripple' }
    }))

    // Simulate onStart
    visitOptions.onStart()
    expect(form.processing).toBe(true)

    // Simulate onSuccess
    visitOptions.onSuccess({})
    expect(form.processing).toBe(false)
    expect(form.wasSuccessful).toBe(true)
  })

  it('sets validation errors reactively', () => {
    const { post, form } = useForm({ name: '' })
    post('/users')

    const visitOptions = vi.mocked(router.visit).mock.calls[0][1] as any
    
    // Simulate onError
    visitOptions.onError({ name: 'The name field is required.' })

    expect(form.errors.name).toBe('The name field is required.')
    expect(form.hasErrors).toBe(true)
    expect(form.processing).toBe(false)
  })

  it('can reset data to initial values', () => {
    const { form, reset } = useForm({ count: 0 })
    form.count = 10
    expect(form.count).toBe(10)

    reset()
    expect(form.count).toBe(0)
  })
})
