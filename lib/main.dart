// A bare-bones Flutter demo of:
//  - Layout: Row, Column, Stack
//  - StatelessWidget and StatefulWidget
//  - Local state (setState) and Global state (InheritedWidget)
//  - Gestures: Tap, Double Tap, Pinch, Drag, Flick, Dismissible,
//    IgnorePointer, Draggable, DragTarget, Scrollable
//  - Raw pointer Listener: PointerDown/Move/Up/Cancel events
//  - Form validated with GlobalKey<FormState>, TextEditingController,
//    and a custom form field widget

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

void main() {
  // The global state wraps the whole app so every screen can reach it.
  runApp(const AppStateScope(child: MyApp()));
}

// ===========================================================================
// GLOBAL STATE (StatefulWidget + InheritedWidget + setState)
// ===========================================================================

class Entry {
  final int id;
  final String name;
  final int age;
  const Entry(this.id, this.name, this.age);
}

/// Holds the global state and exposes it to the tree through [_AppInherited].
class AppStateScope extends StatefulWidget {
  final Widget child;
  const AppStateScope({super.key, required this.child});

  /// Use in build(): the widget rebuilds when the global state changes.
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_AppInherited>();
    assert(scope != null, 'No AppStateScope found above this widget');
    return scope!.state;
  }

  /// Use in callbacks (onTap, onPressed...): reads without subscribing.
  static AppState read(BuildContext context) {
    return context.getInheritedWidgetOfExactType<_AppInherited>()!.state;
  }

  @override
  State<AppStateScope> createState() => AppState();
}

class AppState extends State<AppStateScope> {
  int globalTaps = 0;
  int _nextId = 3;
  final List<Entry> entries = [
    const Entry(0, 'Alice', 25),
    const Entry(1, 'Bob', 31),
    const Entry(2, 'Charlie', 19),
  ];

  // Every change goes through setState(), which rebuilds _AppInherited
  // and notifies all widgets that called AppStateScope.of(context).
  void incrementTaps() => setState(() => globalTaps++);

  void addEntry(String name, int age) =>
      setState(() => entries.add(Entry(_nextId++, name, age)));

  void removeEntry(int id) =>
      setState(() => entries.removeWhere((e) => e.id == id));

  @override
  Widget build(BuildContext context) {
    return _AppInherited(state: this, child: widget.child);
  }
}

class _AppInherited extends InheritedWidget {
  final AppState state;
  const _AppInherited({required this.state, required super.child});

  // A new _AppInherited is only built after setState(), so always notify.
  @override
  bool updateShouldNotify(_AppInherited oldWidget) => true;
}

// ===========================================================================
// APP + HOME (StatelessWidgets; base layout = Stack > Column > Row)
// ===========================================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Basics',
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
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Flutter Basics'),
          bottom: const TabBar(tabs: [
            Tab(icon: Icon(Icons.touch_app), text: 'Gestures'),
            Tab(icon: Icon(Icons.list), text: 'Lists'),
            Tab(icon: Icon(Icons.edit), text: 'Form'),
          ]),
        ),
        // Base structure: a Stack holding the main Column plus a floating button.
        body: Stack(
          children: [
            const Column(
              children: [
                GlobalStatusBar(),
                Expanded(
                  child: TabBarView(
                    // Disable tab swiping so it doesn't fight the drag/flick demos.
                    physics: NeverScrollableScrollPhysics(),
                    children: [GesturesTab(), ListsTab(), FormTab()],
                  ),
                ),
              ],
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.small(
                onPressed: () => AppStateScope.read(context).incrementTaps(),
                child: const Icon(Icons.add),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stateless widget that displays the global state.
class GlobalStatusBar extends StatelessWidget {
  const GlobalStatusBar({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text('Global taps: ${app.globalTaps}'),
          Text('Entries: ${app.entries.length}'),
        ],
      ),
    );
  }
}

/// Small reusable coloured box with centred text.
class DemoBox extends StatelessWidget {
  final Color color;
  final String text;
  const DemoBox({super.key, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, textAlign: TextAlign.center),
    );
  }
}

// ===========================================================================
// TAB 1: GESTURES
// ===========================================================================

class GesturesTab extends StatelessWidget {
  const GesturesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(8),
      child: Column(
        children: [
          SizedBox(
            height: 90,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: TapBox()),
                SizedBox(width: 8),
                Expanded(child: FlickBox()),
              ],
            ),
          ),
          SizedBox(height: 8),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: PinchBox()),
                SizedBox(width: 8),
                Expanded(child: DragArea()),
              ],
            ),
          ),
          SizedBox(height: 8),
          IgnorePointerDemo(),
          SizedBox(height: 8),
          SizedBox(height: 110, child: PointerListenerBox()),
        ],
      ),
    );
  }
}

/// Tap + Double Tap. Local state (setState) and global state together.
class TapBox extends StatefulWidget {
  const TapBox({super.key});

  @override
  State<TapBox> createState() => _TapBoxState();
}

class _TapBoxState extends State<TapBox> {
  int _localTaps = 0; // local state
  String _label = 'Tap or\ndouble tap';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _localTaps++;
          _label = 'Tap\n(local: $_localTaps)';
        });
        AppStateScope.read(context).incrementTaps(); // global state
      },
      onDoubleTap: () => setState(() => _label = 'Double tap!'),
      child: DemoBox(color: Colors.orange.shade200, text: _label),
    );
  }
}

/// Flick = a fast swipe, detected from the release velocity.
class FlickBox extends StatefulWidget {
  const FlickBox({super.key});

  @override
  State<FlickBox> createState() => _FlickBoxState();
}

class _FlickBoxState extends State<FlickBox> {
  String _label = 'Flick me\n← →';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragEnd: (DragEndDetails details) {
        final velocity = details.primaryVelocity ?? 0;
        setState(() {
          if (velocity.abs() > 800) {
            _label = velocity > 0 ? 'Flicked right →' : '← Flicked left';
          } else {
            _label = 'Too slow,\nflick faster';
          }
        });
      },
      child: DemoBox(color: Colors.green.shade200, text: _label),
    );
  }
}

/// Pinch to zoom using the scale gesture.
class PinchBox extends StatefulWidget {
  const PinchBox({super.key});

  @override
  State<PinchBox> createState() => _PinchBoxState();
}

class _PinchBoxState extends State<PinchBox> {
  double _scale = 1.0;
  double _baseScale = 1.0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: (_) => _baseScale = _scale,
      onScaleUpdate: (ScaleUpdateDetails d) {
        setState(() => _scale = (_baseScale * d.scale).clamp(0.5, 3.0).toDouble());
      },
      onDoubleTap: () => setState(() => _scale = 1.0), // reset zoom
      child: ClipRect(
        child: Container(
          color: Colors.pink.shade50,
          alignment: Alignment.center,
          child: Transform.scale(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.zoom_in, size: 40),
                Text('Pinch\n${_scale.toStringAsFixed(2)}x',
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Drag a square around inside a Stack using Positioned.
class DragArea extends StatefulWidget {
  const DragArea({super.key});

  @override
  State<DragArea> createState() => _DragAreaState();
}

class _DragAreaState extends State<DragArea> {
  static const double _size = 50;
  Offset _pos = const Offset(10, 10);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxX = (constraints.maxWidth - _size).clamp(0.0, double.infinity);
        final maxY = (constraints.maxHeight - _size).clamp(0.0, double.infinity);
        return Container(
          color: Colors.blue.shade50,
          child: Stack(
            children: [
              const Positioned(
                right: 4,
                bottom: 4,
                child: Text('Drag the square'),
              ),
              Positioned(
                left: _pos.dx,
                top: _pos.dy,
                child: GestureDetector(
                  onPanUpdate: (DragUpdateDetails d) {
                    setState(() {
                      _pos = Offset(
                        (_pos.dx + d.delta.dx).clamp(0.0, maxX).toDouble(),
                        (_pos.dy + d.delta.dy).clamp(0.0, maxY).toDouble(),
                      );
                    });
                  },
                  child: Container(
                    width: _size,
                    height: _size,
                    color: Colors.blue,
                    child: const Icon(Icons.open_with, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// IgnorePointer: when on, the button below stops receiving touches.
class IgnorePointerDemo extends StatefulWidget {
  const IgnorePointerDemo({super.key});

  @override
  State<IgnorePointerDemo> createState() => _IgnorePointerDemoState();
}

class _IgnorePointerDemoState extends State<IgnorePointerDemo> {
  bool _ignoring = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('IgnorePointer'),
        Switch(
          value: _ignoring,
          onChanged: (v) => setState(() => _ignoring = v),
        ),
        Expanded(
          child: IgnorePointer(
            ignoring: _ignoring,
            child: ElevatedButton(
              onPressed: () => AppStateScope.read(context).incrementTaps(),
              child: Text(_ignoring ? 'Ignored' : 'Tap (+1 global)'),
            ),
          ),
        ),
      ],
    );
  }
}

/// Raw pointer events via Listener.
class PointerListenerBox extends StatefulWidget {
  const PointerListenerBox({super.key});

  @override
  State<PointerListenerBox> createState() => _PointerListenerBoxState();
}

class _PointerListenerBoxState extends State<PointerListenerBox> {
  String _lastEvent = 'Touch this area';
  Offset _position = Offset.zero;
  int _down = 0, _move = 0, _up = 0, _cancel = 0;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (PointerDownEvent e) => setState(() {
        _lastEvent = 'PointerDownEvent';
        _position = e.localPosition;
        _down++;
      }),
      onPointerMove: (PointerMoveEvent e) => setState(() {
        _lastEvent = 'PointerMoveEvent';
        _position = e.localPosition;
        _move++;
      }),
      onPointerUp: (PointerUpEvent e) => setState(() {
        _lastEvent = 'PointerUpEvent';
        _position = e.localPosition;
        _up++;
      }),
      // Fired when the system interrupts a touch (e.g. an incoming call).
      onPointerCancel: (PointerCancelEvent e) => setState(() {
        _lastEvent = 'PointerCancelEvent';
        _cancel++;
      }),
      child: Container(
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.purple.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Listener: $_lastEvent\n'
          'at (${_position.dx.toStringAsFixed(0)}, ${_position.dy.toStringAsFixed(0)})\n'
          'down $_down · move $_move · up $_up · cancel $_cancel',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

// ===========================================================================
// TAB 2: DRAGGABLE / DRAGTARGET / DISMISSIBLE / SCROLLABLE
// ===========================================================================

class ListsTab extends StatefulWidget {
  const ListsTab({super.key});

  @override
  State<ListsTab> createState() => _ListsTabState();
}

class _ListsTabState extends State<ListsTab> {
  static const Map<String, Color> _colors = {
    'Red': Colors.red,
    'Green': Colors.green,
    'Blue': Colors.blue,
  };
  String? _dropped; // local state

  Widget _chip(String name, {double opacity = 1}) {
    return Opacity(
      opacity: opacity,
      child: CircleAvatar(
        radius: 24,
        backgroundColor: _colors[name],
        child: Text(name[0], style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context); // global state

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              // Draggable items
              for (final name in _colors.keys)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Draggable<String>(
                    data: name,
                    feedback: Material(
                      color: Colors.transparent,
                      child: _chip(name),
                    ),
                    childWhenDragging: _chip(name, opacity: 0.3),
                    child: _chip(name),
                  ),
                ),
              const Spacer(),
              // Drop zone
              DragTarget<String>(
                onAcceptWithDetails: (DragTargetDetails<String> details) {
                  setState(() => _dropped = details.data);
                },
                builder: (context, candidateData, rejectedData) {
                  final hovering = candidateData.isNotEmpty;
                  return Container(
                    width: 110,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: hovering
                          ? Colors.yellow.shade200
                          : (_colors[_dropped] ?? Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(_dropped ?? 'Drop here'),
                  );
                },
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text('Scroll the list · swipe an item to dismiss it'),
        ),
        // Scrollable list (ListView builds on Scrollable) with Dismissible items.
        Expanded(
          child: Scrollbar(
            child: ListView.builder(
              itemCount: app.entries.length,
              itemBuilder: (context, index) {
                final entry = app.entries[index];
                return Dismissible(
                  key: ValueKey(entry.id),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    AppStateScope.read(context).removeEntry(entry.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${entry.name} removed')),
                    );
                  },
                  child: ListTile(
                    leading: CircleAvatar(child: Text(entry.name[0])),
                    title: Text(entry.name),
                    subtitle: Text('Age: ${entry.age}'),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// TAB 3: FORM (GlobalKey<FormState>, TextEditingController, custom widget)
// ===========================================================================

class FormTab extends StatelessWidget {
  const FormTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add an entry', style: TextStyle(fontSize: 18)),
          SizedBox(height: 12),
          PersonForm(),
        ],
      ),
    );
  }
}

/// Custom form widget: a reusable, pre-styled TextFormField.
class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}

class PersonForm extends StatefulWidget {
  const PersonForm({super.key});

  @override
  State<PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends State<PersonForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  String _lastSubmitted = ''; // local state

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  /// Clears validation errors (FormState.reset) and the text (controllers).
  void _clearForm() {
    _formKey.currentState!.reset();
    _nameController.clear();
    _ageController.clear();
  }

  void _submit() {
    final FormState form = _formKey.currentState!;
    if (!form.validate()) return;

    // Retrieve the text through the controllers.
    final String name = _nameController.text.trim();
    final int age = int.parse(_ageController.text.trim());

    AppStateScope.read(context).addEntry(name, age); // global state
    setState(() => _lastSubmitted = '$name ($age)'); // local state

    _clearForm();
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added $name — see the Lists tab')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            controller: _nameController,
            label: 'Name',
            icon: Icons.person,
            validator: (value) {
              final v = value?.trim() ?? '';
              if (v.isEmpty) return 'Please enter a name';
              if (v.length < 2) return 'Name must be at least 2 characters';
              return null;
            },
          ),
          const SizedBox(height: 12),
          CustomTextField(
            controller: _ageController,
            label: 'Age',
            icon: Icons.cake,
            keyboardType: TextInputType.number,
            validator: (value) {
              final age = int.tryParse(value?.trim() ?? '');
              if (age == null) return 'Please enter a whole number';
              if (age < 1 || age > 120) return 'Age must be between 1 and 120';
              return null;
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Submit'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: _clearForm,
                  child: const Text('Reset'),
                ),
              ),
            ],
          ),
          if (_lastSubmitted.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text('Last submitted: $_lastSubmitted'),
            ),
        ],
      ),
    );
  }
}