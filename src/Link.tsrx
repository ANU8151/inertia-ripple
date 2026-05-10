import { router, Method, VisitOptions } from '@inertiajs/core'

export interface LinkProps extends VisitOptions {
  href: string
  method?: Method
  as?: string
  children?: any
  [key: string]: any
}

/**
 * Link component that intercepts navigation and uses the Inertia router.
 */
export component Link({
  href,
  method = 'get',
  data = {},
  replace = false,
  preserveScroll = false,
  preserveState = null,
  only = [],
  headers = {},
  queryStringArrayFormat = 'brackets',
  onBefore = () => {},
  onStart = () => {},
  onProgress = () => {},
  onSuccess = () => {},
  onError = () => {},
  onCancel = () => {},
  onFinish = () => {},
  as: Tag = 'a',
  children,
  ...props
}: LinkProps) {
  const handleClick = (event: MouseEvent) => {
    if (shouldIntercept(event)) {
      event.preventDefault()
      
      router.visit(href, {
        method,
        data,
        replace,
        preserveScroll,
        preserveState,
        only,
        headers,
        queryStringArrayFormat,
        onBefore,
        onStart,
        onProgress,
        onSuccess,
        onError,
        onCancel,
        onFinish,
      })
    }
  }

  const shouldIntercept = (event: MouseEvent): boolean => {
    const isModifierKey = event.ctrlKey || event.metaKey || event.shiftKey || event.altKey
    const isLeftClick = event.button === 0
    const isTargetBlank = (event.currentTarget as HTMLAnchorElement | null)?.target === '_blank'

    return !isModifierKey && isLeftClick && !isTargetBlank && !event.defaultPrevented
  }

  <Tag 
    href={Tag === 'a' ? href : undefined} 
    onClick={handleClick} 
    {...props}
  >
    {children}
  </Tag>
}
