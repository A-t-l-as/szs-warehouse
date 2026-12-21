import { useState } from 'react';
import { register } from '../api/auth.ts';
import type { ChangeEvent, SubmitEvent, ReactNode } from 'react';
import type { RegisterRequest } from '../types/auth.ts';

const PESEL_RE = /^[0-9]{11}$/;
const PHONE_RE = /^\+?[0-9 ()-]{7,20}$/;
const EMAIL_RE = /^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$/i;
const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;

export function RegisterPage({
  onRegistered,
  onBack,
}: {
  onRegistered: () => void;
  onBack: () => void;
}): ReactNode {
  const [firstName, setFirstName] = useState<string>('');
  const [lastName, setLastName] = useState<string>('');
  const [pesel, setPesel] = useState<string>('');
  const [birthDate, setBirthDate] = useState<string>('');
  const [address, setAddress] = useState<string>('');
  const [phone, setPhone] = useState<string>('');
  const [email, setEmail] = useState<string>('');
  const [password, setPassword] = useState<string>('');
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState<boolean>(false);

  const validate = (): string | null => {
    if (!firstName.trim()) {
      return 'Imię jest wymagane';
    }
    if (!lastName.trim()) {
      return 'Nazwisko jest wymagane';
    }
    if (!PESEL_RE.test(pesel)) {
      return 'PESEL musi mieć 11 cyfr';
    }
    if (!DATE_RE.test(birthDate)) {
      return 'Data urodzenia musi być w formacie YYYY-MM-DD';
    }
    if (!address.trim()) {
      return 'Adres jest wymagany';
    }
    if (!PHONE_RE.test(phone)) {
      return 'Telefon musi pasować do formatu (np. +48 123 456 789)';
    }
    if (!EMAIL_RE.test(email)) {
      return 'Nieprawidłowy email';
    }
    if (password.length < 8) {
      return 'Hasło musi mieć min. 8 znaków';
    }
    return null;
  };

  const onSubmit: (e: SubmitEvent) => Promise<void> = async (e: SubmitEvent): Promise<void> => {
    e.preventDefault();
    setError(null);
    const v = validate();
    if (v) {
      setError(v);
      return;
    }
    setBusy(true);
    try {
      const data: RegisterRequest = {
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        pesel,
        birthDate,
        address: address.trim(),
        phone: phone.trim(),
        email: email.trim().toUpperCase(),
        password,
      };
      await register(data);
      onRegistered();
    } catch (e) {
      console.error('Register failed:', e);
      setError('Nie udało się zarejestrować. Sprawdź dane i spróbuj ponownie.');
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="login-screen">
      <form className="login-card" onSubmit={onSubmit}>
        <h1>Rejestracja</h1>

        <div className="field">
          <label htmlFor="reg-firstName">Imię</label>
          <input
            id="reg-firstName"
            value={firstName}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setFirstName(e.target.value)}
            required
          />
        </div>

        <div className="field">
          <label htmlFor="reg-lastName">Nazwisko</label>
          <input
            id="reg-lastName"
            value={lastName}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setLastName(e.target.value)}
            required
          />
        </div>

        <div className="field">
          <label htmlFor="reg-pesel">PESEL (11 cyfr)</label>
          <input
            id="reg-pesel"
            value={pesel}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setPesel(e.target.value)}
            required
          />
        </div>

        <div className="field">
          <label htmlFor="reg-birthDate">Data urodzenia</label>
          <input
            id="reg-birthDate"
            type="date"
            value={birthDate}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setBirthDate(e.target.value)}
            required
          />
        </div>

        <div className="field">
          <label htmlFor="reg-address">Adres</label>
          <input
            id="reg-address"
            value={address}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setAddress(e.target.value)}
            required
          />
        </div>

        <div className="field">
          <label htmlFor="reg-phone">Telefon</label>
          <input
            id="reg-phone"
            value={phone}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setPhone(e.target.value)}
            required
          />
        </div>

        <div className="field">
          <label htmlFor="reg-email">Email</label>
          <input
            id="reg-email"
            type="email"
            value={email}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setEmail(e.target.value)}
            required
          />
        </div>

        <div className="field">
          <label htmlFor="reg-password">Hasło (min. 8 znaków)</label>
          <input
            id="reg-password"
            type="password"
            value={password}
            onChange={(e: ChangeEvent<HTMLInputElement>) => setPassword(e.target.value)}
            required
          />
        </div>

        {error && <div className="error">{error}</div>}

        <div className="login-actions">
          <button className="btn" type="submit" disabled={busy}>
            {busy ? 'Rejestracja. . .' : 'Zarejestruj się'}
          </button>
          <button className="btn btn-secondary" type="button" onClick={onBack}>
            Wróć do logowania
          </button>
        </div>
      </form>
    </div>
  );
}
