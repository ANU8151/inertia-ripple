import { Page, VisitOptions, Method } from '@inertiajs/core'

export interface PageState {
  component: any
  props: Page['props']
  key?: string | number
}

export interface CreateInertiaAppOptions {
  id?: string
  resolve: (name: string) => any | Promise<any>
  setup: (props: { el: HTMLElement; App: any; props: any }) => void | Promise<void>
  progress?: false | {
    delay?: number
    color?: string
    includeCSS?: boolean
    showSpinner?: boolean
  }
}

export interface LinkProps extends VisitOptions {
  href: string
  method?: Method
  as?: string
  children?: any
  [key: string]: any
}

export interface FormState<T extends object> {
  data: T
  errors: Record<string, string>
  hasErrors: boolean
  processing: boolean
  progress: { percentage: number } | null
  wasSuccessful: boolean
  recentlySuccessful: boolean
  isDirty: boolean
}
