import { pageState } from './store'

/**
 * The root App component for Ripple-TS Inertia.
 */
export component App() {
  if (pageState.component) {
    const Component = pageState.component
    
    // Renders the dynamic component with reactive props.
    // The key forces a re-mount when preserveState is false.
    <Component {...pageState.props} key={pageState.key} />
  }
}
