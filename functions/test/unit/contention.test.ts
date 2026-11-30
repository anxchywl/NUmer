import { runJoin } from '../../src/groups/contention';
import { db } from '../../src/shared/admin';

describe('runJoin', () => {
  const run = jest.spyOn(db, 'runTransaction');

  afterAll(() => run.mockRestore());

  it('names contention so that the app can try again', async () => {
    run.mockRejectedValueOnce(Object.assign(new Error('Too much contention on these documents.'), { code: 10 }));
    await expect(runJoin(async () => 1)).rejects.toMatchObject({ code: 'aborted' });
  });

  it('passes on every other failure', async () => {
    const failure = Object.assign(new Error('permission'), { code: 7 });
    run.mockRejectedValueOnce(failure);
    await expect(runJoin(async () => 1)).rejects.toBe(failure);
  });
});
