// Guard (Codemagic build 4, December 2026): an unpinned Xcode broke the iOS
// archive when Codemagic moved `latest` to Xcode 27.2. The toolchain is pinned
// on purpose, and every pod builds for the app's own minimum (15.0).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('codemagic.yaml pins an explicit Xcode version', () {
    final yaml = File('codemagic.yaml').readAsStringSync();
    final match = RegExp(r'^\s*xcode:\s*(\S+)', multiLine: true).firstMatch(yaml);
    expect(match, isNotNull, reason: 'environment.xcode is missing');
    final version = match!.group(1)!;
    expect(
      RegExp(r'^\d+\.\d+(\.\d+)?$').hasMatch(version),
      isTrue,
      reason: 'xcode must be an explicit version, not "$version" '
          '(latest/edge move under our feet)',
    );
  });

  test('the Podfile raises every pod to the app minimum deployment target', () {
    final podfile = File('ios/Podfile').readAsStringSync();
    expect(podfile, contains("platform :ios, '15.0'"));
    expect(
      RegExp(r"IPHONEOS_DEPLOYMENT_TARGET'\] = '15\.0'").allMatches(podfile).length,
      greaterThanOrEqualTo(2),
      reason: 'both the Pods project and each pod target must be floored at 15.0',
    );
  });
}
