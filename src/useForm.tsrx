import { track, effect, untrack, RippleObject } from 'ripple'
import { router, VisitOptions, Method } from '@inertiajs/core'

/**
 * useForm helper for managing form state and submissions in Ripple-TS.
 */
export function useForm<T extends object>(initialData: T) {
  // We use track() to create a unified reactive object.
  // In Ripple, &[form] allows us to access properties directly and reactively.
  let &[form]: any = track(new RippleObject({
    ...initialData,
    errors: {} as Record<string, string>,
    hasErrors: false,
    processing: false,
    progress: null as { percentage: number } | null,
    wasSuccessful: false,
    recentlySuccessful: false,
    isDirty: false,
  }))

  // Keep track of initial data for resets and dirty checks
  const defaults = new RippleObject({ ...initialData })
  let recentlySuccessfulTimeout: ReturnType<typeof setTimeout>
  let cancelToken: (() => void) | null = null

  // Auto-track dirty state whenever any of the data fields change
  effect(() => {
    let dirty = false
    Object.keys(initialData).forEach(key => {
      if ((form as any)[key] !== (defaults as any)[key]) {
        dirty = true
      }
    })
    untrack(() => {
      form.isDirty = dirty
    })
  })

  const submit = (method: Method, url: string, options: VisitOptions = {}) => {
    const data = {} as any
    // Extract only the actual data fields
    Object.keys(initialData).forEach(key => {
      data[key] = (form as any)[key]
    })

    router.visit(url, {
      ...options,
      method,
      data,
      onBefore: (visit) => {
        form.wasSuccessful = false
        form.recentlySuccessful = false
        clearTimeout(recentlySuccessfulTimeout)
        return options.onBefore?.(visit)
      },
      onStart: (visit) => {
        form.processing = true
        return options.onStart?.(visit)
      },
      onProgress: (progress) => {
        form.progress = progress as any
        return options.onProgress?.(progress)
      },
      onCancelToken: (token) => {
        cancelToken = token.cancel
        return options.onCancelToken?.(token)
      },
      onSuccess: (page) => {
        form.processing = false
        form.progress = null
        form.errors = {}
        form.hasErrors = false
        form.wasSuccessful = true
        form.recentlySuccessful = true
        recentlySuccessfulTimeout = setTimeout(() => {
          form.recentlySuccessful = false
        }, 2000)
        return options.onSuccess?.(page)
      },
      onError: (errors) => {
        form.processing = false
        form.progress = null
        form.errors = errors
        form.hasErrors = Object.keys(errors).length > 0
        return options.onError?.(errors)
      },
      onFinish: (visit) => {
        cancelToken = null
        form.processing = false
        form.progress = null
        return options.onFinish?.(visit)
      },
    })
  }

  return {
    // The reactive form data and state
    form: form as T & {
      errors: Record<string, string>
      hasErrors: boolean
      processing: boolean
      progress: { percentage: number } | null
      wasSuccessful: boolean
      recentlySuccessful: boolean
      isDirty: boolean
    },

    // Submission methods
    submit,
    get: (url: string, options?: VisitOptions) => submit('get', url, options),
    post: (url: string, options?: VisitOptions) => submit('post', url, options),
    put: (url: string, options?: VisitOptions) => submit('put', url, options),
    patch: (url: string, options?: VisitOptions) => submit('patch', url, options),
    delete: (url: string, options?: VisitOptions) => submit('delete', url, options),

    // Cancel active request
    cancel: () => {
      if (cancelToken) {
        cancelToken()
      }
    },

    // Extract current form data fields only
    data: () => {
      const data = {} as any
      Object.keys(initialData).forEach(key => {
        data[key] = (form as any)[key]
      })
      return data as T
    },

    // Get or update default values
    defaults: (keyOrData?: keyof T | Partial<T>, value?: any) => {
      if (keyOrData === undefined) {
        Object.keys(initialData).forEach(key => {
          (defaults as any)[key] = (form as any)[key]
        })
      } else if (typeof keyOrData === 'string') {
        (defaults as any)[keyOrData] = value
      } else {
        Object.assign(defaults, keyOrData)
      }
    },

    // Data management
    setData: (keyOrData: keyof T | Partial<T>, value?: any) => {
      if (typeof keyOrData === 'string') {
        (form as any)[keyOrData] = value
      } else {
        Object.assign(form, keyOrData)
      }
    },

    reset: (...fields: (keyof T)[]) => {
      if (fields.length === 0) {
        Object.assign(form, defaults)
      } else {
        fields.forEach(field => {
          (form as any)[field] = (defaults as any)[field]
        })
      }
    },

    // Error management
    setError: (fieldOrErrors: string | Record<string, string>, value?: string) => {
      if (typeof fieldOrErrors === 'string') {
        form.errors[fieldOrErrors] = value!
      } else {
        form.errors = { ...form.errors, ...fieldOrErrors }
      }
      form.hasErrors = Object.keys(form.errors).length > 0
    },

    clearErrors: (...fields: string[]) => {
      if (fields.length === 0) {
        form.errors = {}
      } else {
        fields.forEach(field => {
          delete form.errors[field]
        })
      }
      form.hasErrors = Object.keys(form.errors).length > 0
    },
  }
}
