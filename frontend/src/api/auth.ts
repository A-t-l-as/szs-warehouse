import { apiFetch, setToken, clearToken, getToken } from './http.ts';
import type { LoginRequest, RegisterRequest } from '../types/auth.ts';

export async function login(data: LoginRequest): Promise<string> {
  const res: Response = await apiFetch(
    '/api/auth/login',
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data),
    },
    {
      auth: false,
    },
  );
  const raw: string = (await res.text()).trim();
  const token: string = raw.startsWith('"') ? (JSON.parse(raw) as string) : raw;

  if (!token) {
    throw new Error('Empty token from /auth/login');
  }
  setToken(token);
  return token;
}

export async function register(data: RegisterRequest): Promise<void> {
  await apiFetch(
    '/api/auth/register',
    {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data),
    },
    {
      auth: false,
    },
  );
}

export function isLoggedIn(): boolean {
  return getToken() !== null;
}

export async function logout(): Promise<void> {
  try {
    await apiFetch('/api/auth/logout', { method: 'POST' }, { auth: true });
  } catch {
    /* empty */
  } finally {
    clearToken();
  }
}
