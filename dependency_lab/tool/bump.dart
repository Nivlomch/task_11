import 'dart:io';

void main(List<String> a) {
  for (final d in Directory('packages').listSync().whereType<Directory>()) {
    final f = File('${d.path}/pubspec.yaml');
    f.writeAsStringSync(f.readAsStringSync().replaceFirst(RegExp(r'^version: .*', multiLine: true), 'version: ${a[0]}'));
  }
}
