import * as functions from 'firebase-functions/v1';
import * as logger from 'firebase-functions/logger';
import { db } from '../shared/admin';
import { registrar, StaleTimetableError, syncRooms } from './sync';

export const syncRoomsScheduled = functions
  .runWith({ timeoutSeconds: 300, memory: '256MB' })
  .pubsub.schedule('0 8,11,14,17,20 * * *')
  .timeZone('Asia/Almaty')
  .onRun(async () => {
    try {
      const changed = await syncRooms(db, registrar, Date.now());
      logger.info('room schedule read', { changed });
    } catch (error) {
      const stale = error instanceof StaleTimetableError;
      const message = stale ? error.message : 'Registrar refresh failed';
      logger.write({
        severity: 'ERROR',
        event: 'registrar_refresh_error',
        reason: stale ? 'stale' : 'failed',
        message,
      });
      // the runtime also logs rejected runs, including any upstream error text
      throw new Error(message);
    }
  });
