enum HomeWidgetKind { today, habits, upcoming, week, group, gpa, market }

enum HomeWidgetSize {
  small(1, 1),
  medium(2, 1),
  large(2, 2);

  const HomeWidgetSize(this.columns, this.rows);

  final int columns;
  final int rows;
}

class HomePlacement {
  const HomePlacement({
    required this.id,
    required this.kind,
    required this.size,
  });

  final int id;
  final HomeWidgetKind kind;
  final HomeWidgetSize size;

  HomePlacement resized(HomeWidgetSize size) =>
      HomePlacement(id: id, kind: kind, size: size);

  @override
  bool operator ==(Object other) =>
      other is HomePlacement &&
      other.id == id &&
      other.kind == kind &&
      other.size == size;

  @override
  int get hashCode => Object.hash(id, kind, size);
}
