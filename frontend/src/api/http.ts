const TOKEN_KEY = 'szs.token';

export class ApiError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.name = 'ApiError';
    this.status = status;
  }
}

export function getToken(): string | null {
  return localStorage.getItem(TOKEN_KEY);
}

export function setToken(token: string): void {
  localStorage.setItem(TOKEN_KEY, token);
}

export function clearToken(): void {
  localStorage.removeItem(TOKEN_KEY);
}

const NO_RETRY_PATHS: string[] = [
  '/api/auth/login',
  '/api/auth/register',
  '/api/auth/renew',
  // '/api/auth/logout',
];

let renewPromise: Promise<string | null> | null = null;

async function renewToken(): Promise<string | null> {
  if (renewPromise) {
    return renewPromise;
  }

  renewPromise = (async () => {
    const token: string | null = getToken();
    if (!token) {
      return null;
    }

    const res: Response = await fetch('/api/auth/renew', {
      method: 'POST',
      headers: { Authorization: `Session-${token}` },
    });

    if (!res.ok) {
      clearToken();
      return null;
    }

    const raw: string = (await res.text()).trim();
    const newToken: string = raw.startsWith('"') ? (JSON.parse(raw) as string) : raw;

    if (!newToken) {
      clearToken();
      return null;
    }
    setToken(newToken);
    return newToken;
  })().finally(() => {
    renewPromise = null;
  });
  return renewPromise;
}

export async function apiFetch(
  input: string,
  init: RequestInit = {},
  opts: { auth?: boolean } = {},
): Promise<Response> {
  const { auth = true } = opts;
  const url: string = input.startsWith('/') ? input : `/${input}`;
  const isNoRetry: boolean = NO_RETRY_PATHS.some((p: string): boolean => url.startsWith(p));

  const doRequest: (token: string | null) => Promise<Response> = (
    token: string | null,
  ): Promise<Response> => {
    const headers = new Headers(init.headers);
    if (auth && token) {
      headers.set('Authorization', `Session-${token}`);
    }
    return fetch(url, { ...init, headers });
  };

  let res: Response = await doRequest(auth ? getToken() : null);

  if ((res.status === 403 || res.status === 401) && auth && !isNoRetry) {
    const newToken: string | null = await renewToken();
    if (newToken) {
      res = await doRequest(newToken);
    } else {
      clearToken();
      window.location.reload();
      throw new ApiError(res.status, 'Session expired.');
    }
  }

  if (!res.ok) {
    let message: string = res.statusText;
    try {
      const body: unknown = await res.json();
      if (
        body !== null &&
        typeof body === 'object' &&
        'message' in body &&
        typeof body.message === 'string'
      ) {
        message = body.message;
      }
    } catch {
      /* empty */
    }
    throw new ApiError(res.status, message);
  }
  return res;
}
