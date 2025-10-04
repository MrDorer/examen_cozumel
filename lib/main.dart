import 'package:flutter/material.dart';
//App para un contador en pantalla usando:
//- Scaffold: Appbar, body, bottomNavigationBar
//- Disponer su UI con Column y Row, children multiples
//- Manejar el estado con setState
//- Usar un AnimatedSwitcher para animar el contador y
//  SnackBar para la acción de deshacer.

void main() {
  runApp(const ContadorApp());
}

class ContadorApp extends StatelessWidget {
  const ContadorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Contador App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CounterPage(),
    );
  }
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage>
    with SingleTickerProviderStateMixin {
  int _counter = 0;
  late AnimationController animationController;
  bool _modoRapido = false;
  final TextEditingController _counterController = TextEditingController();
  int get _step => _modoRapido ? 5 : 1;

  // List to track last actions
  final List<String> _lastActions = [];

  void _addAction(String action) {
    setState(() {
      _lastActions.insert(0, action); // newest on top
      if (_lastActions.length > 3) {
        _lastActions.removeLast();
      }
    });
  }

  void _increment() {
    if (_counter == 800) return;
    final parsed = int.tryParse(_counterController.text);
    if (parsed != null && parsed >= 1) {
      setState(() {
        _counter = parsed + _counter;
      });
      _addAction('Agregado $parsed');
    } else {
      setState(() {
        _counter += _step;
      });
      _addAction('Agregado $_step');
    }

    if (_counter < 480) {
      animationController.duration = const Duration(seconds: 1);
      animationController.repeat();
    } else if (_counter < 800) {
      animationController.duration = const Duration(seconds: 2);
      animationController.repeat();
    } else {
      animationController.stop();
    }

    _counterController.text = '0';
  }

  void _decrement() {
    if (_counter == 0) return;
    final parsed = int.tryParse(_counterController.text);
    if (parsed != null && parsed >= 1) {
      setState(() {
        _counter = _counter - parsed;
        if (_counter < 0) _counter = 0;
      });
      _addAction('Reducido por $parsed');
    } else {
      setState(() {
        _counter -= _step;
      });
      _addAction('Reducido por $_step');
    }

    if (_counter < 480) {
      animationController.duration = const Duration(seconds: 1);
      animationController.repeat();
    } else if (_counter < 800) {
      animationController.duration = const Duration(seconds: 2);
      animationController.repeat();
    } else {
      animationController.stop();
    }

    _counterController.text = '0';
  }

  void _reset() {
    final anterior = _counter;
    setState(() {
      _counter = 0;
      _counterController.text = '0';
    });
    _addAction('Counter reset');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Contador reiniciado'),
        action: SnackBarAction(
          label: 'Deshacer',
          onPressed: () {
            setState(() {
              _counter = anterior;
              _counterController.text = _counter.toString();
              _addAction('Undo reset');
            });
          },
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void initState() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    animationController.repeat();

    _counterController.text = _counter.toString();
    super.initState();
  }

  @override
  void dispose() {
    animationController.dispose();
    _counterController.dispose();
    super.dispose();
  }

  void _updateFromInput(String value) {
    final parsed = int.tryParse(value);
    if (parsed != null && parsed >= 0) {
      setState(() {
        _counter = parsed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contador (flutter)'),
        actions: [
          IconButton(
            tooltip: 'Acerca de',
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showAboutDialog(
                context: context,
                applicationName: 'ContadorApp',
                applicationVersion: '1.0',
                children: const [
                  Text(
                    'Ejercicio para practicar Scaffold, ColumnRow, Estado y animaciones '
                    'con AnimatedSwitcher.',
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Clicks',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w300),
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Text(
                '$_counter',
                key: ValueKey<int>(_counter),
                style: TextStyle(
                  color: _counter == 0
                      ? Colors.red
                      : _counter <= 10
                      ? Colors.green
                      : Colors.blue,
                  fontSize: 80,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _counterController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Set counter',
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              title: const Text('Modo rapido (5 por click)'),
              value: _modoRapido,
              onChanged: (v) => setState(() {
                _modoRapido = v;
              }),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildLuz(Colors.red, _counter > 800),
                _buildLuz(Colors.yellow, _counter > 480 && _counter < 800),
                _buildLuz(Colors.green, _counter < 480),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [_driveBoat(_counter, animationController)],
            ),
            const SizedBox(height: 20),
            const Text(
              'Últimas acciones:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(
              height: 80,
              child: ListView.builder(
                itemCount: _lastActions.length,
                itemBuilder: (context, index) {
                  return Text(_lastActions[index]);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          FloatingActionButton(
            heroTag: 'AddToCounter',
            onPressed: _increment,
            tooltip: 'Incrementar',
            backgroundColor: const Color.fromARGB(255, 181, 188, 244),
            child: const Icon(Icons.add),
          ),
          FloatingActionButton(
            heroTag: 'RemoveFromCounter',
            onPressed: _decrement,
            tooltip: 'Decrementar',
            backgroundColor: const Color.fromARGB(255, 181, 188, 244),
            child: const Icon(Icons.remove),
          ),
          FloatingActionButton(
            heroTag: 'ResetCounter',
            onPressed: _reset,
            tooltip: 'Reiniciar cuenta',
            backgroundColor: const Color.fromARGB(255, 181, 188, 244),
            child: const Icon(Icons.restart_alt),
          ),
        ],
      ),
    );
  }
}

Widget _buildLuz(Color color, bool encendido) {
  return Container(
    width: 80,
    height: 90,
    margin: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: encendido ? color : color.withOpacity(0.3),
      border: Border.all(color: Colors.black, width: 2),
    ),
  );
}

Widget _driveBoat(int colorActivo, AnimationController animationController) {
  return Container(
    width: 350,
    height: 90,
    margin: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(shape: BoxShape.rectangle),
    child: AlignTransition(
      alignment: Tween<Alignment>(
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
      ).animate(animationController),
      child: Image.network(
        'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQAcRsy5cW5TMFzvcEzCxe_h2zXyauYGxbMpA&s',
        width: 60,
        height: 60,
        fit: BoxFit.contain,
      ),
    ),
  );
}
