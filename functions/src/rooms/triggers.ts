import * as functions from 'firebase-functions/v1';
import { db } from '../shared/admin';
import { registrar, syncRooms } from './sync';

export const syncRoomsScheduled = functions
  .runWith({ timeoutSeconds: 300, memory: '256MB' })
  .pubsub.schedule('0 8,11,14,17,20 * * *')
  .timeZone('Asia/Almaty')
  .onRun(async () => {
    const changed = await syncRooms(db, registrar, Date.now());
    functions.logger.info('room schedule read', { changed });
  });
