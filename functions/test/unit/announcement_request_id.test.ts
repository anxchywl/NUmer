import { announcementId, defaultRequestId, parseRequestId } from '../../src/feed/announcement_input';

describe('announcement request ids', () => {
  it('maps one author and request id to one document id', () => {
    expect(announcementId('owner-script', 'abcdefgh')).toBe(announcementId('owner-script', 'abcdefgh'));
    expect(announcementId('owner-script', 'abcdefgh')).not.toBe(announcementId('editor', 'abcdefgh'));
    expect(announcementId('owner-script', 'abcdefgh')).toMatch(/^[0-9a-f]{20}$/);
  });

  it('derives a valid request id from the file content', () => {
    const id = defaultRequestId('{"title":{"en":"Hi"}}');

    expect(id).toBe(defaultRequestId('{"title":{"en":"Hi"}}'));
    expect(id).not.toBe(defaultRequestId('{"title":{"en":"Hello"}}'));
    expect(parseRequestId(id)).toBe(id);
  });

  it.each([['short', 'abc'], ['a slash', 'abc/defgh'], ['a number', 12345678]])('rejects %s', (_, value) => {
    expect(() => parseRequestId(value)).toThrow('requestId is invalid.');
  });
});
