import { describe, it, expect, vi, beforeEach } from 'vitest'
import { setPageState, pageState } from '../src/store'
import { usePage } from '../src/usePage'

describe('usePage', () => {
  beforeEach(() => {
    setPageState({ component: null, props: {}, key: undefined })
  })

  it('reflects updates to the global page state', () => {
    const page = usePage()
    expect(page.props).toEqual({})

    setPageState({
      component: 'Test',
      props: { user: 'John' },
      key: 123
    })

    expect(page.props.user).toBe('John')
    expect(page.key).toBe(123)
  })
})
