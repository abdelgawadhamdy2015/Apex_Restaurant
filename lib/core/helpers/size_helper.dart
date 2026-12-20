import 'package:flutter/widgets.dart';

class SizeHelper {
  static double? _width;
  static double? _height;
  static bool _isTablet = false;

  static double? get width => _width;
  static double? get height => _height;
  static bool get isTablet => _isTablet;
  static bool get isMobile => !_isTablet;

  /// Initializes the screen classification from the physical view's logical size.
  /// This can safely be called before runApp, without requiring a MediaQuery.
  static void init(Size size) {
    _width = size.width;
    _height = size.height;
    _isTablet = size.shortestSide >= 600;
  }
}
