import { nudgeData } from '../../src/nudges/nudge_data';

describe('nudgeData', () => {
  it('sends the tap to the groups tab of the target account', () => {
    expect(nudgeData('group', 'sender', 'target')).toEqual({
      type: 'nudge',
      route: '/tab/groups',
      args: '{"uid":"target"}',
      groupId: 'group',
      senderId: 'sender',
      targetUserId: 'target',
    });
  });
});
