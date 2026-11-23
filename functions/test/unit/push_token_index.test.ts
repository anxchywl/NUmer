import { readFileSync } from 'fs';
import { join } from 'path';

const indexFile = join(__dirname, '../../../firestore/firestore.indexes.json');

// the emulator answers any query, so only this notices a missing collection group index
describe('push token index', () => {
  it('lets the owner lookup query every fcmTokens collection', () => {
    const indexes = JSON.parse(readFileSync(indexFile, 'utf8'));
    const override = (indexes.fieldOverrides as Array<Record<string, any>>).find(
      (entry) => entry.collectionGroup === 'fcmTokens' && entry.fieldPath === 'token',
    );

    expect(override?.indexes).toContainEqual({ order: 'ASCENDING', queryScope: 'COLLECTION_GROUP' });
    expect(override?.indexes).toContainEqual({ order: 'ASCENDING', queryScope: 'COLLECTION' });
  });
});
