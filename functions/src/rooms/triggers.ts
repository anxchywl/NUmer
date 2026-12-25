import * as functions from 'firebase-functions/v1';
import * as logger from 'firebase-functions/logger';
import { db } from '../shared/admin';
import { registrar, StaleTimetableError, syncRooms, syncSeats } from './sync';

const zone = 'Asia/Almaty';
const runtime = functions.runWith({ timeoutSeconds: 300, memory: '256MB' });

async function reported(name: string, sync: typeof syncRooms): Promise<void> {
  try {
    const changed = await sync(db, registrar, Date.now());
    logger.info(name, { changed });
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
}

export const syncRoomsScheduled = runtime.pubsub
  .schedule('0 8,11,14,17,20 * * *')
  .timeZone(zone)
  .onRun(() => reported('room schedule read', syncRooms));

// away from the full hour, when the whole timetable is read
export const syncSeatsScheduled = runtime.pubsub
  .schedule('7,22,37,52 * * * *')
  .timeZone(zone)
  .onRun(() => reported('seats read', syncSeats));
