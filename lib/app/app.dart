import 'package:flutter/material.dart';
import '../data/repositories/decision_repository.dart';
import 'navigation.dart';
import 'theme.dart';

class ParallelApp extends StatefulWidget {
  final ParallelAppController? controller;

  const ParallelApp({super.key, this.controller});

  @override
  State<ParallelApp> createState() => _ParallelAppState();
}

class _ParallelAppState extends State<ParallelApp> {
  late final ParallelAppController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ParallelAppController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ParallelControllerScope(
      controller: _controller,
      child: MaterialApp(
        title: 'Parallel',
        debugShowCheckedModeBanner: false,
        theme: ParallelTheme.darkTheme,
        home: const ParallelShell(),
      ),
    );
  }
}
