import { effect } from 'ripple'

export interface HeadProps {
  children?: any
}

/**
 * Head component for managing document meta-tags.
 * Use this to set <title>, <meta>, <link> etc. dynamically.
 */
export component Head({ children }: HeadProps) {
  let container: HTMLElement | undefined
  let tags: HTMLElement[] = []
  let originalTitle: string = document.title

  effect(() => {
    if (container) {
      // 1. Remove previous tags managed by this instance
      tags.forEach(tag => tag.remove())

      // 2. Collect child elements
      const childNodes = Array.from(container.childNodes).filter(
        node => node.nodeType === Node.ELEMENT_NODE
      ) as HTMLElement[]

      // 3. Clone and append new tags to document.head
      tags = childNodes.map(tag => {
        const clone = tag.cloneNode(true) as HTMLElement
        document.head.appendChild(clone)
        return clone
      })

      // 4. Update document title if a <title> child is present
      const titleTag = childNodes.find(tag => tag.tagName.toLowerCase() === 'title')
      if (titleTag) {
        document.title = titleTag.textContent || ''
      }

      // Cleanup when unmounting or before re-running the effect
      return () => {
        tags.forEach(tag => tag.remove())
        tags = []
        if (titleTag) {
          document.title = originalTitle
        }
      }
    }
  })

  // Render children into a hidden container so we can pluck them
  <div ref={container} style="display: none;">
    {children}
  </div>
}
