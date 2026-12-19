import { useEffect, useState } from 'react';

type Theme = 'light' | 'dark';
const KEY = 'szs.theme';

function getInitialTheme(): Theme {
  const attr: string | null = document.documentElement.getAttribute('data-theme');
  if (attr === 'dark' || attr === 'light') {
    return attr;
  }
  return 'light';
}

export function useTheme(): { theme: Theme; toggle: () => void } {
  const [theme, setTheme] = useState<Theme>(getInitialTheme);

  useEffect((): void => {
    document.documentElement.setAttribute('data-theme', theme);
    localStorage.setItem(KEY, theme);
  }, [theme]);
  const toggle: () => void = (): void =>
    setTheme((t: Theme): 'light' | 'dark' => (t === 'dark' ? 'light' : 'dark'));

  return { theme, toggle };
}
