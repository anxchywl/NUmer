import 'package:numer_app/features/gradus/gradus.dart';

// in the place of the one it changes, a new one goes last
List<WorkItem> putWork(List<WorkItem> work, WorkItem item) =>
    work.any((other) => other.id == item.id)
    ? [for (final other in work) other.id == item.id ? item : other]
    : [...work, item];

List<WorkItem> dropWork(List<WorkItem> work, String? id) => [
  for (final other in work)
    if (other.id != id) other,
];
