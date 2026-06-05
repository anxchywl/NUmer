import * as functions from 'firebase-functions/v1';

const maxEventAgeMs = 3600 * 1000;

// retried functions drop old events, as firebase documents, so one failing event cannot retry for days
export function isStaleEvent(context: functions.EventContext, name: string, nowMs = Date.now()): boolean {
  const ageMs = nowMs - Date.parse(context.timestamp);
  if (!(ageMs > maxEventAgeMs)) return false;
  functions.logger.warn('stale_event_dropped', { name, eventId: context.eventId });
  return true;
}
