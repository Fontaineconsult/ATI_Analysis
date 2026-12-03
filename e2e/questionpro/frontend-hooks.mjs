// Node module hooks that let a plain Node script import the React app's pure utilities
// (app/frontend/src/src/**) unchanged. CRA source is ESM with extensionless relative
// imports inside a package that is not "type": "module", so Node needs two things:
// a ".js" added to extensionless relative specifiers, and an explicit ESM format.
import { existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const FRONTEND = '/app/frontend/src/src/';
const inFrontend = (url) => url && url.replace(/\\/g, '/').includes(FRONTEND);

export async function resolve(specifier, context, nextResolve) {
    if (inFrontend(context.parentURL) && specifier.startsWith('.') && !/\.[cm]?js$/.test(specifier)) {
        const candidate = new URL(`${specifier}.js`, context.parentURL);
        if (existsSync(fileURLToPath(candidate))) return nextResolve(candidate.href, context);
    }
    return nextResolve(specifier, context);
}

export async function load(url, context, nextLoad) {
    if (inFrontend(url) && url.endsWith('.js')) {
        return nextLoad(url, { ...context, format: 'module' });
    }
    return nextLoad(url, context);
}
