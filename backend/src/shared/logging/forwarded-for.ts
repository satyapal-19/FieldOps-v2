import type { IncomingMessage, ServerResponse } from 'node:http';

const IPV4_WITH_PORT = /^(\d{1,3}(?:\.\d{1,3}){3}):\d{1,5}$/;
const BRACKETED_IPV6 = /^\[([0-9A-Fa-f:.]+)\](?::\d{1,5})?$/;

/**
 * IIS ARR adds the client's port to X-Forwarded-For unless told not to ("10.0.0.5:51234"). Express
 * would then see each connection as a new address, which defeats per-address rate limits and fills
 * audit rows with ports. Removes ports only; it never changes which entry is trusted.
 */
export function withoutForwardedPorts(header: string): string {
  return header
    .split(',')
    .map((entry) => {
      const value = entry.trim();
      return value.match(IPV4_WITH_PORT)?.[1] ?? value.match(BRACKETED_IPV6)?.[1] ?? value;
    })
    .join(', ');
}

/** Express middleware form. Runs before anything reads req.ip, which is worked out on first use. */
export function stripForwardedPorts(req: IncomingMessage, _res: ServerResponse, next: () => void): void {
  const header = req.headers['x-forwarded-for'];
  if (typeof header === 'string') req.headers['x-forwarded-for'] = withoutForwardedPorts(header);
  next();
}
