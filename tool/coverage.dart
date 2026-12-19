// Prints the line coverage of the data and domain layers, without generated
// code and drift table definitions. Run `flutter test --coverage` first.
import 'dart:io';

void main() {
  final report = File('coverage/lcov.info');
  if (!report.existsSync()) {
    stderr.writeln('No coverage/lcov.info. Run: flutter test --coverage');
    exitCode = 1;
    return;
  }

  final inScope = {
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && _isInScope(_normalize(file.path)))
        _normalize(file.path),
  };
  final reported = <String>{};
  var totalFound = 0;
  var totalHit = 0;
  var path = '';
  var found = 0;
  var hit = 0;

  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      path = _normalize(line.substring(3));
      found = hit = 0;
    } else if (line.startsWith('DA:')) {
      // DA:<line number>,<times run>
      found++;
      if (!line.endsWith(',0')) hit++;
    } else if (line == 'end_of_record' && inScope.contains(path)) {
      reported.add(path);
      totalFound += found;
      totalHit += hit;
      stdout.writeln('${_percent(hit, found)}  $hit/$found  $path');
    }
  }

  // A file that no test loads is missing from the report, and would make the
  // total look better than it is. Files without code are missing as well.
  for (final path in inScope.difference(reported)) {
    stdout.writeln('     -  not in the report  $path');
  }
  stdout.writeln(
    '\ndata + domain: ${_percent(totalHit, totalFound)} '
    '($totalHit of $totalFound lines)',
  );
}

bool _isInScope(String path) =>
    RegExp('/(data|domain)/').hasMatch(path) &&
    path.endsWith('.dart') &&
    !path.endsWith('.g.dart') &&
    !path.endsWith('.freezed.dart') &&
    !path.endsWith('/tables.dart');

String _normalize(String path) => path.replaceAll(r'\', '/');

String _percent(int hit, int found) =>
    found == 0 ? '-' : '${(100 * hit / found).toStringAsFixed(1)}%';
