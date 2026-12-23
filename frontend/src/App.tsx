import { type ReactNode, useState } from 'react';
import { isLoggedIn, logout } from './api/auth.ts';
import { LoginPage } from './pages/LoginPage.tsx';
import { StockPage } from './pages/StockPage.tsx';
import { ThemeToggle } from './components/ThemeToggle.tsx';
import { DeliveryPage } from './pages/DeliveryPage.tsx';
import { RegisterPage } from './pages/RegisterPage.tsx';
import { ConsentBanner } from './components/ConsentBanner.tsx';
import { EditPartPage } from './pages/EditPartPage.tsx';
import { ArchivePartPage } from './pages/ArchivePage.tsx';

type Tab = 'stock' | 'delivery' | 'edit' | 'archive';

const TABS: { key: Tab; label: string }[] = [
  { key: 'stock', label: 'Stan magazynu' },
  { key: 'delivery', label: 'Przyjmij dostawę' },
  { key: 'edit', label: 'Modyfikuj wpis' },
  { key: 'archive', label: 'Usuń/Archiwizuj wpis' },
];

// function Placeholder({ title }: { title: string }) {
//   return (
//     <div className="placeholder-card">
//       <h2>{title}</h2>
//       <p>Ta sekcja jest w przygotowaniu.</p>
//     </div>
//   );
// }

export default function App(): ReactNode {
  const [loggedIn, setLoggedIn] = useState<boolean>(isLoggedIn());
  const [tab, setTab] = useState<Tab>('stock');
  const [authView, setAuthView] = useState<'login' | 'register'>('login');

  const handleLogout: () => void = async (): Promise<void> => {
    try {
      await logout();
    } catch {
      /* empty */
    }
    setTab('stock');
    setLoggedIn(false);
    // alert('Poprawne wylogowanie z systemu.');
  };

  if (!loggedIn) {
    if (authView === 'register') {
      return (
        <>
          <ConsentBanner />
          <ThemeToggle className="theme-toggle theme-toggle-fixed" />
          <RegisterPage
            onRegistered={() => setAuthView('login')}
            onBack={() => setAuthView('login')}
          />
        </>
      );
    }
    return (
      <>
        <ConsentBanner />
        <ThemeToggle className="theme-toggle theme-toggle-fixed" />
        <LoginPage
          onLoggedIn={() => setLoggedIn(true)}
          onRegister={() => setAuthView('register')}
        />
      </>
    );
  }
  return (
    <>
      <ConsentBanner />
      <div className="app-shell">
        <header className="topbar">
          <span className="brand">SZS · Magazyn</span>

          <nav className="tabs">
            {TABS.map((t: { key: Tab; label: string }): ReactNode => (
              <button
                key={t.key}
                className={`tab${tab === t.key ? ' active' : ''}`}
                onClick={(): void => setTab(t.key)}
              >
                {t.label}
              </button>
            ))}
          </nav>

          <span className="spacer" />

          <ThemeToggle />
          <button className="btn btn-secondary" onClick={handleLogout}>
            Wyloguj
          </button>
        </header>

        <main className="content">
          {tab === 'stock' && <StockPage />}
          {tab === 'delivery' && <DeliveryPage />}
          {tab === 'edit' && <EditPartPage />}
          {tab === 'archive' && <ArchivePartPage />}
        </main>
      </div>
    </>
  );
}
