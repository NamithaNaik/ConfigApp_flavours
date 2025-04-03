import 'dart:async';

import 'package:flutter/material.dart';

class LimitedExecutor {
  int _count = 0;
  int _maxCount = 0;
  bool _isRunning = false;

  void execute(int count, VoidCallback action) {
    if (_isRunning) return;

    _isRunning = true;
    _maxCount = count;
    _count = 0;

    Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_count >= _maxCount) {
        timer.cancel();
        _isRunning = false;
        return;
      }
      action();
      _count++;
    });
  }
}
