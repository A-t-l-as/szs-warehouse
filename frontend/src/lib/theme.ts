import { useEffect, useState } from 'react'

type Theme = 'light' | 'dark'
const KEY = 'szs.theme'

function getInitialTheme(): Theme {
  const saved: string | null = localStorage.getItem(KEY)
  if (saved === 'dark' || saved === 'light') return saved
  return window.matchMedia?.('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'
}

export function useTheme():{ theme: Theme; toggle: () => void }
{
  const [theme, setTheme] = useState<Theme>(getInitialTheme)

  useEffect((): void => {
    document.documentElement.setAttribute('data-theme', theme)
    localStorage.setItem(KEY, theme)
  }, [theme])
  const toggle: () => void = (): void => setTheme((t: Theme): 'light' | 'dark' => (t === 'dark' ? 'light' : 'dark'))

  return { theme, toggle }
}