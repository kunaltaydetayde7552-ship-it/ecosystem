// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@TestOn('vm')
library;

import 'dart:io';

import 'package:firehose/src/github.dart';
import 'package:firehose/src/health/coverage.dart';
import 'package:firehose/src/health/lcov.dart';
import 'package:firehose/src/repo.dart';
import 'package:test/test.dart';

void main() {
  test('LCOV parser', () {
    final parsed =
        parseLCOV('test/lcov.info', relativeTo: Directory.current.path);
    expect(
      parsed.values,
      orderedEquals([
        1.0,
        0.02857142857142857,
        0.8,
        0.8333333333333334,
        0.40625,
        0.0,
        1.0,
        0.0,
      ]),
    );
  });
  test('Compare coverage', () async {
    final coverages = FakeHealth().compareCoveragesFor(
      [GitFile('lib/testfile.dart', FileStatus.modified, Directory.current)],
      Directory('base_path_does_not_exist'),
    );

    expect(coverages.coveragePerFile,
        {'lib/testfile.dart': Change(newCoverage: 0.7, oldCoverage: 0.5)});
  });
  test('Compare coverage only considers files under lib', () {
    final coverages = FakeHealth().compareCoveragesFor(
      [
        GitFile('lib/testfile.dart', FileStatus.modified, Directory.current),
        GitFile('example/example.dart', FileStatus.modified, Directory.current),
        GitFile('tool/tool.dart', FileStatus.modified, Directory.current),
      ],
      Directory('base_path_does_not_exist'),
    );

    expect(coverages.coveragePerFile.keys, contains('lib/testfile.dart'));
    expect(
      coverages.coveragePerFile.keys,
      isNot(contains('example/example.dart')),
    );
    expect(coverages.coveragePerFile.keys, isNot(contains('tool/tool.dart')));
  });
}

class FakeHealth extends Coverage {
  FakeHealth() : super(true, [], Directory.current, [], 'dart');

  @override
  Map<String, double> getCoverage(Package? package) {
    Map<String, double> result;
    if (package == null) {
      // as 'base_path_does_not_exist'
      result = {'lib/testfile.dart': 0.5};
    } else {
      result = {'lib/testfile.dart': 0.7};
    }
    return result;
  }
}
