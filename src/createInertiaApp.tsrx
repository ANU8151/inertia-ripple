import { router, Page, setupProgress } from '@inertiajs/core'
import { setPageState } from './store'
import type { CreateInertiaAppOptions } from './types'

/**
 * Bootstraps the Ripple-TS Inertia application.
 */
export async function createInertiaApp({
  id = 'app',
  resolve,
  setup,
  progress = {
    delay: 250,
    color: '#29d',
    includeCSS: true,
    showSpinner: false,
  },
}: CreateInertiaAppOptions): Promise<void> {
  const el = document.getElementById(id)
  
  if (!el) {
    throw new Error(`Inertia root element [${id}] not found.`)
  }

  const initialPage: Page = JSON.parse(el.dataset.page || '{}')
  const initialComponent = await resolve(initialPage.component)

  // Initialize progress bar via @inertiajs/core
  if (progress) {
    setupProgress(progress)
  }

  router.init({
    initialPage,
    resolveComponent: resolve,
    // We avoid destructuring 'component' here as it is a TSRX keyword
    swapComponent: async (args: any) => {
      setPageState({
        component: args.component,
        props: args.page.props,
        key: args.preserveState ? undefined : Date.now(),
        url: args.page.url,
        version: args.page.version || '',
      })
    },
  })

  setPageState({
    component: initialComponent,
    props: initialPage.props,
    key: undefined,
    url: initialPage.url,
    version: initialPage.version || '',
  })

  // Lazy import App to prevent circular deps
  const { App } = await import('./App.tsrx')
  
  await setup({ el, App, props: {} })
}
