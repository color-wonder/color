import React from 'react'

interface BrandWordmarkProps {
  className?: string
}

/**
 * 1:1 replica of the real C.O.L.O.R. header wordmark:
 * "C.O.L.O." in primary ink, "R" in skin primary accent, trailing "." in warm amber.
 */
export const BrandWordmark: React.FC<BrandWordmarkProps> = ({ className = 'text-base' }) => {
  return (
    <span
      className={`inline-flex items-baseline font-extrabold tracking-[0.04em] select-none ${className}`}
      style={{ color: 'var(--text-primary)' }}
    >
      <span>C.O.L.O.</span>
      <span style={{ color: 'var(--primary)' }}>R</span>
      <span style={{ color: 'var(--warm-amber)' }}>.</span>
    </span>
  )
}
