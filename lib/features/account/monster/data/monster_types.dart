import 'monster_kind.dart';

// 19 is nothing: no hat or empty hands
const monsterTypes = [
  MonsterType(id: 'nerd', hats: [19], clothes: [4], items: [0, 8, 7]),
  MonsterType(
    id: 'careless',
    hats: [0, 8, 19],
    clothes: [7],
    items: [2, 19, 4],
  ),
  MonsterType(
    id: 'nightBefore',
    hats: [19, 0],
    clothes: [7, 8],
    items: [1, 22],
  ),
  MonsterType(id: 'gamer', hats: [19], clothes: [5], items: [4, 19]),
  MonsterType(id: 'founder', hats: [19], clothes: [2], items: [4, 1]),
  MonsterType(id: 'cool', hats: [1, 2, 19], clothes: [6], items: [3, 2, 19]),
  MonsterType(id: 'ghost', hats: [6, 0, 19], clothes: [7, 1], items: [4, 19]),
  MonsterType(id: 'theorist', hats: [11], clothes: [0, 1], items: [7]),
  MonsterType(id: 'eternal', hats: [4], clothes: [1, 2], items: [8, 1, 18]),
  MonsterType(
    id: 'foodie',
    hats: [10, 12, 19],
    clothes: [0, 8],
    items: [6, 18, 20, 21, 22, 23, 10, 3],
  ),
  MonsterType(id: 'champion', hats: [3], clothes: [3], items: [12]),
  MonsterType(id: 'romantic', hats: [2, 5, 19], clothes: [1, 3], items: [5]),
  MonsterType(
    id: 'noIdea',
    hats: [9, 12, 7],
    clothes: [0, 1, 8],
    items: [11, 13, 10, 20, 18],
  ),
  MonsterType(id: 'it', hats: [19], clothes: [4, 7, 5], items: [14, 14, 1, 22]),
  MonsterType(id: 'economist', hats: [19], clothes: [2], items: [15, 15, 4]),
  MonsterType(id: 'mathematician', hats: [14], clothes: [4, 2, 0], items: [0]),
  MonsterType(id: 'medic', hats: [16], clothes: [9], items: [1, 4, 8]),
  MonsterType(id: 'engineer', hats: [13], clothes: [7, 0], items: [17, 1, 13]),
  MonsterType(id: 'scientist', hats: [14, 12], clothes: [4, 0], items: [16]),
  MonsterType(id: 'lawyer', hats: [19], clothes: [2], items: [8]),
  MonsterType(id: 'philosopher', hats: [15], clothes: [1], items: [1, 5, 8]),
  MonsterType(
    id: 'designer',
    hats: [15, 19],
    clothes: [4, 8],
    items: [0, 14, 2],
  ),
];
