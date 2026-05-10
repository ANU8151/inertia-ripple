import { router, Page, Method, VisitOptions } from '@inertiajs/core'
import { setPageState } from './store'

export interface CreateInertiaAppOptions {
  id?: string
  resolve: (name: string) => any | Promise<any>
  setup: (props: { el: HTMLElement; App: any; props: any }) => void | Promise<void>
}

/**
 * Bootstraps the Ripple-TS Inertia application.
 */
export async function createInertiaApp({
  id = 'app',
  resolve,
  setup,
}: CreateInertiaAppOptions): Promise<void> {
  const el = document.getElementById(id)
  
  if (!el) {
    throw new Error(`Inertia root element [${id}] not found.`)
  }

  const initialPage: Page = JSON.parse(el.dataset.page || '{}')
  const initialComponent = await resolve(initialPage.component)

  router.init({
    initialPage,
    resolveComponent: resolve,
    swapComponent: async ({ component, page, preserveState }) => {
      setPageState({
        component,
        props: page.props,
        key: preserveState ? undefined : Date.now(),
      })
    },
  })

  setPageState({
    component: initialComponent,
    props: initialPage.props,
    key: undefined,
  })

  // Lazy import App to prevent circular deps with components using router
  const { App } = await import('./App.tsrx')
  
  await setup({ el, App, props: {} })
}
