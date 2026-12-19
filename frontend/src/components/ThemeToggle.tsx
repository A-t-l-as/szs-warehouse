import { useTheme } from '../lib/theme'
import type {ReactNode} from "react";

export function ThemeToggle(): ReactNode {
  const { theme, toggle } = useTheme();
  return (
    <button
      className="theme-toggle"
      onClick={toggle}
      title={theme === 'dark' ? 'Przełącz na jasny' : 'Przełącz na ciemny'}
    >
      {theme === 'dark' ? 'Jasny' : 'Ciemny'}
    </button>
  )
}