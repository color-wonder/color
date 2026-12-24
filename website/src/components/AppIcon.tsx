import React from 'react'
import { assetUrl } from '../data/content'

interface AppIconProps {
  name: string
  className?: string
  style?: React.CSSProperties
}

/**
 * Renders a real C.O.L.O.R. native SVG icon from assets/icons/<name>.svg
 * using CSS mask-image so it inherits the active skin's exact color seamlessly.
 */
export const AppIcon: React.FC<AppIconProps> = ({ name, className = 'h-4 w-4', style }) => {
  const url = assetUrl(`assets/icons/${name}.svg`)
  return (
    <span
      aria-hidden="true"
      className={`inline-block shrink-0 ${className}`}
      style={{
        backgroundColor: 'currentColor',
        WebkitMaskImage: `url(${url})`,
        maskImage: `url(${url})`,
        WebkitMaskRepeat: 'no-repeat',
        maskRepeat: 'no-repeat',
        WebkitMaskPosition: 'center',
        maskPosition: 'center',
        WebkitMaskSize: 'contain',
        maskSize: 'contain',
        ...style,
      }}
    />
  )
}
