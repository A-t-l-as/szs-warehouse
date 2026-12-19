import { useState } from 'react';
import {isLoggedIn} from "./api/auth.ts";
import { LoginPage } from "./pages/LoginPage.tsx";
import { StockPage } from "./pages/StockPage.tsx";

export default function App() {
    const [loggedIn, setLoggedIn] = useState<boolean>(isLoggedIn())

    if (!loggedIn) {
        return <LoginPage onLoggedIn={() => setLoggedIn(true)} />
    }
    return <StockPage/>
}