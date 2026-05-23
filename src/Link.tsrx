import { router } from '@inertiajs/core'
import type { LinkProps } from './types'
import { track } from 'ripple'
export type { LinkProps }

function shouldIntercept(event: MouseEvent): boolean {
  const isLeftClick = event.button === 0
  const hasModifier = event.metaKey || event.ctrlKey || event.altKey || event.shiftKey
  const isTargetSelf = !event.currentTarget || !(event.currentTarget as HTMLAnchorElement).target || (event.currentTarget as HTMLAnchorElement).target === '_self'
  
  return isLeftClick && !hasModifier && isTargetSelf && !event.defaultPrevented
}

export component Link({
  href,
  method = 'get',
  data = {},
  as = 'a',
  children,
  onClick,
  // Exclude Inertia callbacks and visit options from DOM attributes
  onError,
  onSuccess,
  onBefore,
  onStart,
  onProgress,
  onFinish,
  preserveState,
  preserveScroll,
  replace,
  only,
  except,
  headers,
  queryStringArrayFormat,
  async,
  ...props
}: LinkProps) {
  const handleClick = (event: any) => {
    if (onClick) {
      onClick(event)
    }

    if (shouldIntercept(event)) {
      event.preventDefault()
      router.visit(href, {
        method,
        data,
        replace,
        preserveScroll,
        preserveState,
        only,
        except,
        headers,
        queryStringArrayFormat,
        async,
        onBefore,
        onStart,
        onProgress,
        onSuccess,
        onError,
        onFinish,
      })
    }
  }

  let tag: any = track(as)

  <@tag
    href={as === 'a' ? href : undefined}
    onClick={handleClick}
    {...props}
  >
    {children}
  </@tag>
}
