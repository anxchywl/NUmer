// the hash must not change, or scheduled session notifications cannot be cancelled
int sessionNotificationId(String kind, String courseId) {
  final s = '${kind}_$courseId';
  int hash = 0;
  for (int i = 0; i < s.length; i++) {
    hash = (31 * hash + s.codeUnitAt(i)) & 0x7fffffff;
  }
  return hash;
}
