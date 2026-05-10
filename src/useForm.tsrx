import { track } from 'ripple'
import { router, VisitOptions, Method } from '@inertiajs/core'

/**
 * useForm helper for managing form state and submissions.
 */
export function useForm<T extends object>(initialData: T) {
  // We use track() to create a unified reactive object for the form
  let &[form] = track({
    ...initialData,
    errors: {} as Record<string, string>,
    hasErrors: false,
    processing: false,
    progress: null as any,
    wasSuccessful: false,
    recentlySuccessful: false,
    isDirty: false,
  })

  // Helper to trigger navigation
  const submit = (method: Method, url: string, options: VisitOptions = {}) => {
    const data = {} as any
    // Extract only data fields (not the metadata added by track)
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
        return options.onBefore?.(visit)
      },
      onStart: (visit) => {
        form.processing = true
        return options.onStart?.(visit)
      },
      onProgress: (progress) => {
        form.progress = progress
        return options.onProgress?.(progress)
      },
      onSuccess: (page) => {
        form.processing = false
        form.progress = null
        form.errors = {}
        form.hasErrors = false
        form.wasSuccessful = true
        form.recentlySuccessful = true
        setTimeout(() => { form.recentlySuccessful = false }, 2000)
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
        form.processing = false
        form.progress = null
        return options.onFinish?.(visit)
      },
    })
  }

  return {
    // Return the reactive form object
    form,
    
    // REST methods
    submit,
    get: (url: string, options?: VisitOptions) => submit('get', url, options),
    post: (url: string, options?: VisitOptions) => submit('post', url, options),
    put: (url: string, options?: VisitOptions) => submit('put', url, options),
    patch: (url: string, options?: VisitOptions) => submit('patch', url, options),
    delete: (url: string, options?: VisitOptions) => submit('delete', url, options),
    
    // Utility methods
    reset: (...fields: (keyof T)[]) => {
      const keys = fields.length > 0 ? fields : (Object.keys(initialData) as (keyof T)[])
      keys.forEach(key => {
        (form as any)[key] = (initialData as any)[key]
      })
    },
    setError: (field: string | Record<string, string>, value?: string) => {
      if (typeof field === 'string') {
        form.errors[field] = value!
      } else {
        form.errors = { ...form.errors, ...field }
      }
      form.hasErrors = Object.keys(form.errors).length > 0
    },
    clearErrors: (...fields: string[]) => {
      if (fields.length > 0) {
        fields.forEach(field => {
          delete form.errors[field]
        })
      } else {
        form.errors = {}
      }
      form.hasErrors = Object.keys(form.errors).length > 0
    },
  }
}
