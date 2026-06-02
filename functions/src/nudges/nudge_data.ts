// route is where a tap goes, args name the only account it may open it for
export function nudgeData(groupId: string, senderId: string, targetUserId: string) {
  return {
    type: 'nudge',
    route: '/tab/groups',
    args: JSON.stringify({ uid: targetUserId }),
    groupId,
    senderId,
    targetUserId,
  };
}
