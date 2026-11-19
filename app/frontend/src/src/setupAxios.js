// Global axios configuration — imported FIRST in index.js so every service
// module (services/api/*.js all use the default axios instance) inherits it.
//
// 1. withCredentials: the session cookie rides along on every API call.
// 2. 401 interceptor: any API response of 401 means the session is gone
//    (expired, logged out elsewhere, enforcement flipped on) — notify the
//    AuthProvider so the AuthGate drops back to the login screen.
import axios from 'axios';

axios.defaults.withCredentials = true;

let unauthorizedHandler = null;

// AuthProvider registers its state-reset here; keeps this module free of any
// React/router coupling.
export const registerUnauthorizedHandler = (fn) => {
    unauthorizedHandler = fn;
};

// A GET that fails with no response at all (the server reset the HTTP/2 stream or
// dropped the connection) is sent once more after a short pause. Only GETs qualify,
// because a repeated read cannot change data. A request the caller cancelled is never
// retried, and a request that already had its retry is not retried a second time.
export const RETRY_DELAY_MS = 400;

export const shouldRetry = (error) => {
    const config = error?.config;
    if (!config || config.__atiRetried) return false;
    if ((config.method || 'get').toLowerCase() !== 'get') return false;
    if (error.response) return false;
    if (axios.isCancel?.(error) || error.code === 'ERR_CANCELED') return false;
    return true;
};

axios.interceptors.response.use(
    (response) => response,
    async (error) => {
        if (shouldRetry(error)) {
            error.config.__atiRetried = true;
            await new Promise((resolve) => setTimeout(resolve, RETRY_DELAY_MS));
            return axios.request(error.config);
        }
        const status = error?.response?.status;
        const url = error?.config?.url || '';
        // /me and /login legitimately return 401 for "anonymous"/"bad creds" —
        // those are handled locally by the auth service, not as a session drop.
        if (status === 401 && !url.includes('/auth/v1/') && unauthorizedHandler) {
            unauthorizedHandler();
        }
        return Promise.reject(error);
    }
);
