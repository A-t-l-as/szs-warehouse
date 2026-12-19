import { useState } from "react";
import { login } from "../api/auth.ts";
import type { ChangeEvent, SubmitEvent, ReactNode } from 'react';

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
      setError(e instanceof  Error ? e.message : 'Login error.');
    } finally {
      setBusy(false);
    }
  }
  return (
    <form className={"login-page"} onSubmit={onSubmit}>
      <h1>Logowanie</h1>
      <label>
        Email
        <input type="email" value={email} onChange={(e: ChangeEvent<HTMLInputElement>): void => setEmail(e.target.value)} required={true}/>
      </label>
      <label>
        Hasło
        <input type={password} value={password} onChange={(e: ChangeEvent<HTMLInputElement>): void => setPassword(e.target.value)} required={true}/>
      </label>
      {error && <div className="error">{error}</div>}
      <button type={"submit"} disabled={busy}>
        {busy ? 'Logowanie' : 'Zaloguj'}
      </button>
    </form>
  )
}