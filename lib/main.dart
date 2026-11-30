import 'dart:math' as math;

import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Showcase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Showcase')),
      // Base structure: Column > Row, with a Stack inside DragArea.
      body: const Padding(
        padding: EdgeInsets.all(8),
        child: Column(
          children: [
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: TapBox()),
                  SizedBox(width: 8),
                  Expanded(flex: 2, child: PinchBox()),
                ],
              ),
            ),
            SizedBox(height: 8),
            Expanded(child: DragArea()),
            SizedBox(height: 8),
            Expanded(child: ItemList()),
          ],
        ),
      ),
    );
  }
}

/// Reusable coloured box (StatelessWidget).
class DemoBox extends StatelessWidget {
  final Color color;
  final Widget child;
  const DemoBox({super.key, required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}

class TapBox extends StatefulWidget {
  const TapBox({super.key});

  @override
  State<TapBox> createState() => _TapBoxState();
}

class _TapBoxState extends State<TapBox> {
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _taps++),
      child: DemoBox(
        color: Colors.orange.shade200,
        child: Text('TAP me\nTaps: $_taps', textAlign: TextAlign.center),
      ),
    );
  }
}

class PinchBox extends StatefulWidget {
  const PinchBox({super.key});

  @override
  State<PinchBox> createState() => _PinchBoxState();
}

class _PinchBoxState extends State<PinchBox> {
  double _scale = 1.0;
  double _startScale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: (_) => _startScale = _scale,
      onScaleUpdate: (ScaleUpdateDetails details) {
        setState(() {
          _scale = (_startScale * details.scale).clamp(0.5, 3.0).toDouble();
        });
      },
      child: ClipRect(
        child: DemoBox(
          color: Colors.pink.shade100,
          child: Transform.scale(
            scale: _scale,
            child: Text(
              'PINCH me\n${_scale.toStringAsFixed(1)}x',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class DragArea extends StatefulWidget {
  const DragArea({super.key});

  @override
  State<DragArea> createState() => _DragAreaState();
}

class _DragAreaState extends State<DragArea> {
  static const double _boxSize = 60;
  Offset _boxPosition = const Offset(16, 16);
  String _lastEvent = 'Touch anywhere here';
  Offset _pointer = Offset.zero;

  void _onDrag(DragUpdateDetails details) {
    final Size area = context.size!;
    final double maxX = math.max(0, area.width - _boxSize);
    final double maxY = math.max(0, area.height - _boxSize);
    setState(() {
      final next = _boxPosition + details.delta;
      _boxPosition = Offset(
        next.dx.clamp(0.0, maxX).toDouble(),
        next.dy.clamp(0.0, maxY).toDouble(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {

    return Listener(
      onPointerDown: (PointerDownEvent e) => setState(() {
        _lastEvent = 'PointerDownEvent';
        _pointer = e.localPosition;
      }),
      onPointerMove: (PointerMoveEvent e) => setState(() {
        _lastEvent = 'PointerMoveEvent';
        _pointer = e.localPosition;
      }),
      onPointerUp: (PointerUpEvent e) => setState(() {
        _lastEvent = 'PointerUpEvent';
        _pointer = e.localPosition;
      }),
      // Fired when the system interrupts a touch (e.g. an incoming call).
      onPointerCancel: (PointerCancelEvent e) => setState(() {
        _lastEvent = 'PointerCancelEvent';
      }),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Stack(
          children: [
            Positioned(
              left: 8,
              bottom: 8,
              child: Text(
                '$_lastEvent at '
                '(${_pointer.dx.toStringAsFixed(0)}, ${_pointer.dy.toStringAsFixed(0)})',
              ),
            ),
            Positioned(
              left: _boxPosition.dx,
              top: _boxPosition.dy,
              child: GestureDetector(
                onPanUpdate: _onDrag,
                child: Container(
                  width: _boxSize,
                  height: _boxSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('DRAG', style: TextStyle(color: Colors.white)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ItemList extends StatefulWidget {
  const ItemList({super.key});

  @override
  State<ItemList> createState() => _ItemListState();
}

class _ItemListState extends State<ItemList> {
  final List<String> _items = [
    'Apple',
    'Banana',
    'Orange',
    'Pear',
    'Mango',
    'Strawberry',
  ];

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return const Center(child: Text('All items dismissed.'));
    }

    return ListView.builder(
      itemCount: _items.length,
      itemBuilder: (context, index) {
        final item = _items[index];
        return Dismissible(
          key: ValueKey(item), // each item name is unique
          background: Container(color: Colors.red.shade300),
          onDismissed: (_) => setState(() => _items.remove(item)),
          child: ListTile(
            title: Text(item),
            subtitle: const Text('Swipe to dismiss'),
          ),
        );
      },
    );
  }
}