import { type ReactNode, useEffect, useState } from 'react';

export function LogoutPage({ onDone }: { onDone: () => void }): ReactNode {
  const timeout = 5;
  const [seconds, setSeconds] = useState(timeout);

  useEffect((): (() => void) | undefined => {
    if (seconds <= 0) {
      onDone();
      return;
    }
    const t: number = setTimeout((): void => setSeconds((s: number): number => s - 1), 1000);
    return (): void => clearTimeout(t);
  }, [seconds, onDone]);

  return (
    <div className="logout-screen">
      <div className="logout-card">
        <h1>Wylogowano</h1>
        <p>Za chwilę nastąpi przekierowanie do ekranu logowania.</p>
        <div className="logout-countdown">{seconds}</div>
      </div>
    </div>
  );
}
