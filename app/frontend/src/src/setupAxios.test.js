// The response interceptor sends a GET once more when it failed with no response.
// These tests pin which failures qualify for that retry.
jest.mock('axios', () => ({
    __esModule: true,
    default: {
        defaults: {},
        interceptors: { response: { use: jest.fn() } },
        isCancel: jest.fn(),
        request: jest.fn(),
    },
}));

import axios from 'axios';
import { shouldRetry } from './setupAxios';

const networkError = (config) => ({ config, message: 'Network Error' });

beforeEach(() => {
    axios.isCancel.mockReturnValue(false);
});

test('a GET with no response is retried', () => {
    expect(shouldRetry(networkError({ method: 'get' }))).toBe(true);
});

test('a GET that already had its retry is not retried again', () => {
    expect(shouldRetry(networkError({ method: 'get', __atiRetried: true }))).toBe(false);
});

test('writes are never retried', () => {
    ['post', 'put', 'delete', 'patch'].forEach((method) => {
        expect(shouldRetry(networkError({ method }))).toBe(false);
    });
});

test('a GET that got an HTTP response is not retried', () => {
    expect(shouldRetry({ config: { method: 'get' }, response: { status: 500 } })).toBe(false);
});

test('a cancelled GET is not retried', () => {
    expect(shouldRetry({ config: { method: 'get' }, code: 'ERR_CANCELED' })).toBe(false);
    axios.isCancel.mockReturnValue(true);
    expect(shouldRetry(networkError({ method: 'get' }))).toBe(false);
});

test('an error with no request config is not retried', () => {
    expect(shouldRetry({ message: 'boom' })).toBe(false);
});
