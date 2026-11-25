// Copyright (c) 2024-2026 Agical AB. All rights reserved.
// Use of this source code is governed by an MIT-style license that can be
// found in the LICENSE file.

/// Demo: basic scenarios, background steps, tags, scenario outlines, rules, and bullet steps.
///
/// Covers: demo.feature, background.feature, tagged.feature, outline.feature, rules.feature
///
/// Run with: dart test example/demo_test.dart
library;

import 'package:gherkart/gherkart.dart';
import 'package:gherkart/gherkart_io.dart';
import 'package:test/test.dart';

/// Step registry mapping Gherkin steps to test functions via Cucumber Expressions.
///
/// The same three steps handle basic scenarios, background, tags,
/// rules, and scenario outlines — all use simple math operations.
/// (Named placeholders via `StepRegistry.fromMap` and `.mapper()` are also supported.)
final mathSteps = StepRegistry<void>()
  ..given('I have the number {int}', ($, ctx) async {
    _state.number = ctx.arg<int>(0);
  })
  ..when('I add {int}', ($, ctx) async {
    _state.number += ctx.arg<int>(0);
  })
  ..then('the result is {int}', ($, ctx) async {
    expect(_state.number, ctx.arg<int>(0));
  });

/// Simple state holder for the demo.
final _state = _DemoState();

class _DemoState {
  int number = 0;
}

Future<void> main() async {
  setUp(() {
    _state.number = 0;
  });

  await runBddTests<void>(
    rootPaths: [
      'example/features/demo.feature',
      'example/features/background.feature',
      'example/features/tagged.feature',
      'example/features/outline.feature',
      'example/features/rules.feature',
    ],
    registry: mathSteps,
    source: FileSystemSource(),
    adapter: _createTestAdapter(),
    structure: TestStructure.flat,
    output: const BddOutput.steps(),
  );
}

TestAdapter<void> _createTestAdapter() {
  return TestAdapter<void>(
    testFunction: _testFunction,
    group: group,
    setUpAll: setUpAll,
    tearDownAll: tearDownAll,
    fail: (message) => fail(message),
  );
}

void _testFunction(String name, {List<String>? tags, bool skip = false, Future<void> Function(void)? callback}) {
  test(name, () => callback!(null), tags: tags, skip: skip);
}
