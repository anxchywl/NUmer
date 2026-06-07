import * as functions from 'firebase-functions/v1';
import { clientIp } from '../../src/auth/context';

function context(ip: string | undefined, forwardedFor?: string | string[]) {
  const headers = forwardedFor === undefined ? {} : { 'x-forwarded-for': forwardedFor };
  return { rawRequest: { ip, headers } } as unknown as functions.https.CallableContext;
}

describe('clientIp', () => {
  it('takes the address the last proxy added, not one the caller wrote', () => {
    expect(clientIp(context('6.6.6.6', '6.6.6.6, 203.0.113.7'))).toBe('203.0.113.7');
    expect(clientIp(context('6.6.6.6', ['6.6.6.6', '198.51.100.1, 203.0.113.7']))).toBe('203.0.113.7');
  });

  it('skips a trailing Google front-end address', () => {
    expect(clientIp(context('6.6.6.6', '6.6.6.6, 203.0.113.7, 35.191.12.34'))).toBe('203.0.113.7');
    expect(clientIp(context(undefined, '203.0.113.7, 130.211.3.255'))).toBe('203.0.113.7');
    expect(clientIp(context(undefined, '203.0.113.7, 130.211.4.1'))).toBe('130.211.4.1');
    expect(clientIp(context('203.0.113.9', '35.191.0.1'))).toBe('203.0.113.9');
  });

  it('skips trailing private, link-local and loopback entries', () => {
    const tails = ['10.1.2.3', '172.20.0.1', '192.168.1.1', '169.254.0.9', '127.0.0.1', 'fd12::1', 'fe80::1', '::1'];
    for (const tail of tails) {
      expect(clientIp(context(undefined, `6.6.6.6, 203.0.113.7, ${tail}`))).toBe('203.0.113.7');
    }
    expect(clientIp(context(undefined, '203.0.113.7, 10.0.0.1, 35.191.1.1'))).toBe('203.0.113.7');
    expect(clientIp(context(undefined, '2001:db8::7, ::ffff:10.0.0.1'))).toBe('2001:db8::7');
    expect(clientIp(context(undefined, '203.0.113.7, 172.32.0.1'))).toBe('172.32.0.1');
  });

  it('ignores empty entries', () => {
    expect(clientIp(context(undefined, '203.0.113.7, '))).toBe('203.0.113.7');
  });

  it('falls back to the socket address without the header', () => {
    expect(clientIp(context('203.0.113.9'))).toBe('203.0.113.9');
    expect(clientIp(context(undefined))).toBe('');
    expect(clientIp({} as functions.https.CallableContext)).toBe('');
  });

  // the logger keeps the console it found at load, so the spy goes in before a fresh load
  it('logs that a private keyed entry is not public', () => {
    const info = jest.spyOn(console, 'info').mockImplementation(() => undefined);
    jest.isolateModules(() => {
      require('../../src/auth/context').clientIp(context('10.0.0.2', '10.0.0.1'));
    });

    const line = info.mock.calls.map(([entry]) => String(entry)).find((entry) => entry.includes('forwarded_for_shape'));
    info.mockRestore();
    expect(JSON.parse(line!)).toMatchObject({ hops: 1, skippedTail: 1, keyedPublic: false });
  });

  it('logs the header shape once per instance without addresses', () => {
    const info = jest.spyOn(console, 'info').mockImplementation(() => undefined);
    jest.isolateModules(() => {
      const { clientIp: isolated } = require('../../src/auth/context');
      isolated(context('6.6.6.6', '6.6.6.6, 203.0.113.7, 35.191.12.34'));
      isolated(context('6.6.6.6', '203.0.113.8'));
    });

    const lines = info.mock.calls.map(([line]) => String(line)).filter((line) => line.includes('forwarded_for_shape'));
    info.mockRestore();
    expect(lines).toHaveLength(1);
    expect(JSON.parse(lines[0])).toMatchObject({ hops: 3, skippedTail: 1, keyedPublic: true });
    expect(lines[0]).not.toMatch(/\d+\.\d+\.\d+\.\d+/);
  });
});
