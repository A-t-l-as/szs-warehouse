import { useTheme } from '../lib/theme';
import type { ReactNode } from 'react';

export function ThemeToggle({
  className = 'theme-toggle',
}: {
  className?: string | undefined;
}): ReactNode {
  const { theme, toggle } = useTheme();
  return (
    <button
      className={className}
      onClick={toggle}
      title={theme === 'dark' ? 'Przełącz na jasny' : 'Przełącz na ciemny'}
    >
      {theme === 'dark' ? 'Tryb Jasny' : 'Tryb Ciemny'}
    </button>
  );
}
