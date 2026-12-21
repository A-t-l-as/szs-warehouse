import { useState } from 'react';
import type { ReactNode } from 'react';
import { acceptCookieConsent, hasCookieConsent } from '../lib/cookieConsent';

export function ConsentBanner(): ReactNode {
  const [visible, setVisible] = useState<boolean>(() => !hasCookieConsent());

  if (!visible) return null;

  const onAccept: () => void = (): void => {
    acceptCookieConsent();
    setVisible(false);
  };

  return (
    <div className="cookie-banner">
      <span>
        Ta strona korzysta z pamięci przeglądarki do przechowywania sesji i preferencji motywu.
      </span>
      <button className="btn" onClick={onAccept} style={{ marginLeft: 15 }}>
        Akceptuję
      </button>
    </div>
  );
}
