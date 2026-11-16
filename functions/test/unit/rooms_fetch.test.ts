import { fetchAgain } from '../../src/rooms/sync';

describe('registrar connection', () => {
  it('tries once more after a dropped connection', async () => {
    const answer = {} as Response;
    const get = jest.fn().mockRejectedValueOnce(new TypeError('fetch failed')).mockResolvedValueOnce(answer);
    expect(await fetchAgain('https://site.test', get)).toBe(answer);
    expect(get).toHaveBeenCalledTimes(2);
  });

  it('gives up after the second one and does not repeat a timeout', async () => {
    const dropped = jest.fn().mockRejectedValue(new TypeError('fetch failed'));
    await expect(fetchAgain('https://site.test', dropped)).rejects.toThrow('fetch failed');
    expect(dropped).toHaveBeenCalledTimes(2);
    const slow = jest.fn().mockRejectedValue(new DOMException('late', 'TimeoutError'));
    await expect(fetchAgain('https://site.test', slow)).rejects.toThrow('late');
    expect(slow).toHaveBeenCalledTimes(1);
  });
});
