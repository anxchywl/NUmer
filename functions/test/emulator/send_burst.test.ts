import { db } from '../../src/shared/admin';
import { globalSendShards, hitAll, sendLimits, windowRef } from '../../src/auth/rate_limits';
import { clearAuthCollections, startTime } from './auth_helpers';

describe('global send counter', () => {
  beforeEach(async () => {
    await clearAuthCollections();
  });

  afterAll(async () => {
    await db.terminate();
  });

  it('spreads a burst of parallel sends over several documents', async () => {
    const results = await Promise.allSettled(
      Array.from({ length: 60 }, (_, i) => hitAll(sendLimits('verify', { uid: `burst-${i}` }), startTime)),
    );

    expect(results.filter((result) => result.status === 'rejected')).toHaveLength(0);
    const counts = await Promise.all(
      Array.from({ length: globalSendShards }, async (_, shard) => {
        const snap = await windowRef(`send:global:verify:${shard}`, 86400, startTime).get();
        return (snap.data()?.count ?? 0) as number;
      }),
    );
    expect(counts.reduce((sum, count) => sum + count, 0)).toBe(60);
    expect(counts.filter((count) => count > 0).length).toBeGreaterThan(1);
  });

  it('keeps the daily total at 2000', () => {
    expect(sendLimits('reset', {}, 3)).toEqual([
      { key: 'send:global:reset', limit: 2000 / globalSendShards, windowSeconds: 86400, shards: globalSendShards, firstShard: 3 },
    ]);
  });

  it('moves on from a full shard and refuses only when every shard is full', async () => {
    const shardRef = (shard: number) => windowRef(`send:global:verify:${shard}`, 86400, startTime);
    await shardRef(3).set({ count: 2000 / globalSendShards });

    await expect(hitAll(sendLimits('verify', {}, 3), startTime)).resolves.toMatchObject({ allowed: true });
    expect((await shardRef(4).get()).data()?.count).toBe(1);

    for (let shard = 0; shard < globalSendShards; shard++) {
      await shardRef(shard).set({ count: 2000 / globalSendShards });
    }
    await expect(hitAll(sendLimits('verify', {}, 3), startTime)).resolves.toMatchObject({ allowed: false });
  });
});
