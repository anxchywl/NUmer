import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

// one picture of the top of each module as this account last saw it, only on this device
class ModuleShots extends ChangeNotifier {
  ModuleShots({Future<Directory> Function() root = getTemporaryDirectory})
    : _root = root;

  final Future<Directory> Function() _root;
  final _shots = <String, Uint8List?>{};
  Future<void> _last = Future.value();

  // null until it is read, and when there is none in this look
  Uint8List? of(String uid, String id, String look) {
    final name = _name(id, look);
    final key = '$uid/$name';
    if (_shots.containsKey(key)) return _shots[key];
    _shots[key] = null;
    _queue(() async {
      final file = File('${(await _folder(uid)).path}/$name');
      if (!file.existsSync()) return;
      final bytes = await file.readAsBytes();
      // a newer one may have come meanwhile
      _shots[key] ??= bytes;
      notifyListeners();
    });
    return null;
  }

  Future<void> put(String uid, String id, String look, Uint8List png) {
    final name = _name(id, look);
    _shots['$uid/$name'] = png;
    notifyListeners();
    return _queue(() async {
      final folder = await _folder(uid);
      await folder.create(recursive: true);
      await File('${folder.path}/$name').writeAsBytes(png);
    });
  }

  Future<void> clear(String uid) {
    _shots.removeWhere((key, _) => key.startsWith('$uid/'));
    notifyListeners();
    return _queue(() async {
      final folder = await _folder(uid);
      if (folder.existsSync()) await folder.delete(recursive: true);
    });
  }

  static String _name(String id, String look) => '${id}_$look.png';

  Future<Directory> _folder(String uid) async =>
      Directory('${(await _root()).path}/module_shots/$uid');

  // one after another, so clearing also takes what was just written
  Future<void> _queue(Future<void> Function() work) => _last = _last
      .then((_) => work())
      .catchError(
        (_) {},
        // without the picture the panel has its drawing
        test: (error) =>
            error is FileSystemException ||
            error is PlatformException ||
            error is MissingPluginException ||
            error is MissingPlatformDirectoryException,
      );
}
