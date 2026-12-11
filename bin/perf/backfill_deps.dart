// Usage: dart run bin/perf/backfill_deps.dart <app-dir> <entry> <cache-dir>
//
// Makes an old commit's git dependencies resolvable. Branches that a commit's
// pubspec names may since have been deleted, and pub can't fetch commits that
// no branch reaches anymore. The benchmark entry (<entry>, relative to
// <app-dir>) only needs the emulator core, so:
//
// - git dependencies and overrides that <entry> never imports, directly or
//   through the app's own libraries, are removed;
// - the remaining ones become path dependencies on checkouts of their locked
//   commits in <cache-dir>, fetched by SHA.
//
// Both drop the package's pubspec.lock entry; the rest of the lock stays.

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

void main(List<String> args) {
  if (args.length != 3) {
    stderr.writeln('Usage: backfill_deps.dart <app-dir> <entry> <cache-dir>');
    exit(2);
  }

  final app = p.absolute(args[0]);
  final cache = p.absolute(args[2]);
  final pubspecFile = File(p.join(app, 'pubspec.yaml'));
  final pubspec = YamlEditor(pubspecFile.readAsStringSync());
  final name = (loadYaml(pubspecFile.readAsStringSync()) as YamlMap)['name'];
  final lockFile = _findLock(app);
  final lock = lockFile == null
      ? null
      : YamlEditor(lockFile.readAsStringSync());
  final used = importedPackages(
    app: app,
    name: name as String,
    entry: p.join(app, args[1]),
  );
  final changed = <String>{};
  final gitDeps = [
    for (final section in ['dependencies', 'dependency_overrides'])
      for (final MapEntry(key: package, value: spec) in _section(
        pubspec,
        section,
      ).entries)
        if (spec is YamlMap && spec.containsKey('git'))
          (section: section, package: package as String, url: _gitUrl(spec)),
  ];
  final keptUrls = {
    for (final dep in gitDeps)
      if (used.contains(dep.package)) dep.url,
  };

  for (final dep in gitDeps) {
    if (!used.contains(dep.package) && !keptUrls.contains(dep.url)) {
      pubspec.remove([dep.section, dep.package]);
      changed.add(dep.package);
      stdout.writeln('Removed unused git dependency ${dep.package}');

      continue;
    }

    final locked = _lockedGit(lock, dep.package);

    if (locked == null) {
      stdout.writeln('No locked commit for ${dep.package}, leaving it as is');

      continue;
    }

    final checkout = _checkout(cache, locked.url, locked.commit);

    pubspec.update(
      [dep.section, dep.package],
      {'path': p.join(checkout, locked.path)},
    );
    changed.add(dep.package);
    stdout.writeln(
      'Pinned ${dep.package} to ${locked.commit.substring(0, 8)} of '
      '${locked.url}',
    );
  }

  if (changed.isEmpty) {
    return;
  }

  pubspecFile.writeAsStringSync(pubspec.toString());

  if (lock == null || lockFile == null) {
    return;
  }

  final packages = lock.parseAt(['packages']) as YamlMap;

  for (final package in changed) {
    if (packages.containsKey(package)) {
      lock.remove(['packages', package]);
    }
  }

  lockFile.writeAsStringSync(lock.toString());
}

Set<String> importedPackages({
  required String app,
  required String name,
  required String entry,
}) {
  final packages = <String>{};
  final seen = <String>{};
  final queue = [entry];
  final directive = RegExp(
    r'''^\s*(import|export|part)\s[^;]*;''',
    multiLine: true,
  );
  final uri = RegExp(r'''['"]([^'"]+)['"]''');

  while (queue.isNotEmpty) {
    final file = queue.removeLast();

    if (!seen.add(file) || !File(file).existsSync()) {
      continue;
    }

    final source = File(file).readAsStringSync();

    for (final match in directive.allMatches(source)) {
      for (final ref in uri.allMatches(match.group(0)!)) {
        final target = ref.group(1)!;

        if (target.startsWith('dart:')) {
          continue;
        }

        if (target.startsWith('package:')) {
          final package = target.substring(8).split('/').first;

          if (package == name) {
            queue.add(
              p.join(app, 'lib', target.substring(8 + name.length + 1)),
            );
          } else {
            packages.add(package);
          }

          continue;
        }

        queue.add(p.normalize(p.join(p.dirname(file), target)));
      }
    }
  }

  return packages;
}

({String url, String commit, String path})? _lockedGit(
  YamlEditor? lock,
  String package,
) {
  if (lock == null) {
    return null;
  }

  final entry = lock.parseAt([
    'packages',
    package,
  ], orElse: () => wrapAsYamlNode(null));

  if (entry is! YamlMap || entry['source'] != 'git') {
    return null;
  }

  final description = entry['description'] as YamlMap;

  return (
    url: description['url'] as String,
    commit: description['resolved-ref'] as String,
    path: (description['path'] as String?) ?? '.',
  );
}

String _checkout(String cache, String url, String commit) {
  final dir = p.join(cache, commit);

  if (Directory(p.join(dir, '.git')).existsSync()) {
    return dir;
  }

  Directory(dir).createSync(recursive: true);

  for (final command in [
    ['init', '-q'],
    ['fetch', '-q', '--depth', '1', url, commit],
    ['checkout', '-q', 'FETCH_HEAD'],
    ['submodule', 'update', '-q', '--init', '--recursive'],
  ]) {
    final result = Process.runSync('git', command, workingDirectory: dir);

    if (result.exitCode != 0) {
      Directory(dir).deleteSync(recursive: true);
      stderr.write(result.stderr);
      stderr.writeln('Could not fetch $commit from $url');
      exit(1);
    }
  }

  return dir;
}

YamlMap _section(YamlEditor pubspec, String section) {
  final node = pubspec.parseAt([section], orElse: () => wrapAsYamlNode(null));

  return node is YamlMap ? node : YamlMap();
}

String _gitUrl(YamlMap spec) {
  final git = spec['git'];

  return git is YamlMap ? git['url'] as String : git as String;
}

File? _findLock(String dir) {
  var current = dir;

  while (true) {
    final lock = File(p.join(current, 'pubspec.lock'));

    if (lock.existsSync()) {
      return lock;
    }

    final parent = p.dirname(current);

    if (parent == current) {
      return null;
    }

    current = parent;
  }
}
