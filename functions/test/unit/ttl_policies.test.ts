import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const read = (path: string) => readFileSync(join(__dirname, '../../..', path), 'utf8');

it('keeps the manual TTL checklist separate from deployed field overrides', () => {
  const indexes = JSON.parse(read('firestore/firestore.indexes.json'));
  expect(indexes.fieldOverrides.filter((field: { ttl?: boolean }) => field.ttl)).toEqual([]);

  const section = read('docs/INFRASTRUCTURE.md').split('### TTL policies\n')[1].split('\n## ')[0];
  const fields = [...section.matchAll(/`(\w+\.(?:expiresAt|ttlAt))`/g)].map((match) => match[1]);
  expect(section).toContain('declares no TTL policies');
  expect(section).toContain(`these ${new Set(fields).size} fields`);
  expect(fields).toEqual(expect.arrayContaining(['nudges.expiresAt', 'groupInvites.expiresAt', 'authCodes.ttlAt']));

  const release = read('docs/numer2/RELEASE.md');
  expect(release.match(/\.\.\/INFRASTRUCTURE\.md#ttl-policies/g)).toHaveLength(2);
  expect(release).not.toMatch(/`\w+\.(?:expiresAt|ttlAt)`/);
});
