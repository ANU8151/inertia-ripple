import { usePage } from './usePage.tsrx'

/**
 * The root App component for Ripple-TS Inertia.
 */
export component App() {
  const page = usePage()

  if (page.component) {
    const Component = page.component
    
    // Renders the dynamic component with reactive props.
    // The key forces a re-mount when preserveState is false.
    <Component {...page.props} key={page.key} />
  }
}
