import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(initialRoute: '/', routes: {'/': (context) => MyApp()}));
}

class MyApp extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _MyAppState();
  }
}

class _MyAppState extends State<MyApp> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animationChangeSizeIcon;
  late Animation<double> _animationChangeRotationIcon;
  final List<Map<String, dynamic>> _iconList = [
    {'IconData': Icons.favorite, 'color': Colors.red},
    {'IconData': Icons.account_balance, 'color': Colors.greenAccent},
    {'IconData': Icons.ac_unit_rounded, 'color': Colors.lightBlueAccent},
  ];
  int i = 0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 2000),
    );

    _animationChangeSizeIcon = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: 100), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 100, end: 0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _animationChangeRotationIcon = Tween<double>(
      begin: 0,
      end: pi * 2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    _controller.addStatusListener((status) {
      if (_controller.isCompleted) {
        i++;
        if (i >= _iconList.length) {
          i = 0;
        }
        _controller.forward(from: 0);
      }
    });

    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Явні анімації")),
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.rotate(
              angle:
                  _animationChangeRotationIcon.value *
                  _animationChangeRotationIcon.value *
                  0.5,
              child: Icon(
                _iconList[i]['IconData'],
                color: _iconList[i]['color'],
                size: _animationChangeSizeIcon.value,
              ),
            );
          },
        ),
      ),
    );
  }
}
