import { useState } from "react";
import { login } from "../api/auth.ts";
import type { ChangeEvent, SubmitEvent, ReactNode } from 'react';
import { ThemeToggle } from '../components/ThemeToggle';

export function LoginPage({ onLoggedIn }: { onLoggedIn: () => void }): ReactNode {
  const [email, setEmail] = useState<string>('');
  const [password, setPassword] = useState<string>('');
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState<boolean>(false);

  const onSubmit: (e: SubmitEvent) => Promise<void> = async (e: SubmitEvent): Promise<void> => {
    e.preventDefault();
    setError(null);
    setBusy(true);
    try {
      await login({ email: email.trim().toUpperCase(), password });
      onLoggedIn();
    } catch (e) {
      console.error('Login failed:', e);
      setError(`Niepoprawny login lub hasło.`);
    } finally {
      setBusy(false);
    }
  }
  return (
    <div className="login-screen">
      <ThemeToggle />
      <form className="login-card" onSubmit={onSubmit}>
        <h1>Logowanie</h1>

        <div className="field">
          <label htmlFor="login-email">Email</label>
          <input
            id="login-email"
            type="email"
            autoComplete="username"
            value={email}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setEmail(e.target.value)}
            required
          />
        </div>

        <div className="field">
          <label htmlFor="login-password">Hasło</label>
          <input
            id="login-password"
            type="password"
            autoComplete="current-password"
            value={password}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setPassword(e.target.value)}
            required
          />
        </div>

        {error && <div className="error">{error}</div>}

        <div className="login-actions">
          <button className="btn" type="submit" disabled={busy}>
            {busy ? 'Logowanie. . .' : 'Zaloguj się'}
          </button>
          <button
            className="btn btn-secondary"
            type="button"
            onClick={() => alert('bardzo pyszna kawa')}
          >
            Zarejestruj się
          </button>
        </div>
      </form>
    </div>
  )
}