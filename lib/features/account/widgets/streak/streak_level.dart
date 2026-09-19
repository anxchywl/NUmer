// from which day each piece of the sky around the avatar is there
const streakLevels = [1, 3, 7, 14, 30, 50, 100, 200, 365];

int streakLevelOf(int days) =>
    streakLevels.where((from) => days >= from).length;
