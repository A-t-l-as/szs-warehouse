import {type ReactNode, useState} from 'react';
import {isLoggedIn, logoutLocal} from "./api/auth.ts";
import { LoginPage } from "./pages/LoginPage.tsx";
import { StockPage } from "./pages/StockPage.tsx";
import {LogoutPage} from "./pages/LogoutPage.tsx";
import {ThemeToggle} from "./components/ThemeToggle.tsx";

type Tab = 'stock' | 'delivery' | 'edit' | 'archive';

const TABS: { key: Tab; label: string }[] = [
    { key: 'stock', label: 'Stan magazynu' },
    { key: 'delivery', label: 'Przyjmij dostawę' },
    { key: 'edit', label: 'Modyfikuj wpis' },
    { key: 'archive', label: 'Usuń/Archiwizuj wpis' },
]

function Placeholder({ title }: { title: string }) {
    return (
      <div className="placeholder-card">
          <h2>{title}</h2>
          <p>Ta sekcja jest w przygotowaniu.</p>
      </div>
    )
}

export default function App(): ReactNode {
    const [loggedIn, setLoggedIn] = useState<boolean>(isLoggedIn());
    const [tab, setTab] = useState<Tab>('stock');
    const [loggingOut, setLoggingOut] = useState<boolean>(false);

    const handleLogout: () => void = (): void => {
        logoutLocal();
        setTab('stock');
        setLoggingOut(true);
    }

    if (loggingOut) {
      return (
        <>
          <ThemeToggle className="theme-toggle theme-toggle-fixed" />
          <LogoutPage onDone={(): void => {setLoggingOut(false); setLoggedIn(false)}} />
        </>
      );
    }

    if (!loggedIn) {
        return (
          <>
            <ThemeToggle className="theme-toggle theme-toggle-fixed" />
            <LoginPage onLoggedIn={(): void => setLoggedIn(true)} />
          </>
        );
    }
    return (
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
              {tab === 'delivery' && <Placeholder title="Przyjmij dostawę" />}
              {tab === 'edit' && <Placeholder title="Modyfikuj wpis" />}
              {tab === 'archive' && <Placeholder title="Usuń/Archiwizuj wpis" />}
          </main>
      </div>
    )
}