const KEY = 'szs.cookieConsent';

export function hasCookieConsent(): boolean {
  return localStorage.getItem(KEY) === 'accepted';
}

export function acceptCookieConsent(): void {
  localStorage.setItem(KEY, 'accepted');
}
