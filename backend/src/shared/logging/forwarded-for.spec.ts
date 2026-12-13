import { withoutForwardedPorts } from './forwarded-for';

describe('withoutForwardedPorts', () => {
  it.each([
    ['IPv4 with a port', '10.0.0.5:51234', '10.0.0.5'],
    ['IPv4 without a port', '10.0.0.5', '10.0.0.5'],
    ['a list, keeping its order', '8.8.8.8, 10.0.0.5:51234', '8.8.8.8, 10.0.0.5'],
    ['bracketed IPv6 with a port', '[2001:db8::1]:51234', '2001:db8::1'],
    ['bare IPv6, which also has colons', '2001:db8::1', '2001:db8::1'],
    ['something that is not an address', 'unknown', 'unknown'],
  ])('%s', (_name, input, expected) => {
    expect(withoutForwardedPorts(input)).toBe(expected);
  });
});
