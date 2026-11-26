
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/theme/app_theme.dart';

void main() {
  test('FoG Monitor uses dark theme', () {
    expect(AppTheme.darkTheme.brightness, Brightness.dark);
  });
}
