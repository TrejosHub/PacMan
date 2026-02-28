import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Adivina el Número',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late int _numeroSecreto;
  int _intentos = 0;
  int _intentosRestantes = 7;
  int _maxIntentos = 7;
  int _maxNumero = 50;
  int _record = 0;

  bool _modoDificil = false;
  bool _usoPista = false;
  bool _juegoTerminado = false;
  bool _juegoPerdido = false;

  String _mensaje = '';
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<int> _historial = [];

  final List<String> _mensajesIniciales = [
    'Adivina Adivinador',
    '¿Akinator?',
    'Concéntrese pues',
    'Dale pues, tú puedes',
  ];

  @override
  void initState() {
    super.initState();
    _cargarRecord();
    _iniciarJuego();
  }

  Future<void> _cargarRecord() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _record = prefs.getInt('record') ?? 0;
    });
  }

  Future<void> _guardarRecord() async {
    final prefs = await SharedPreferences.getInstance();
    if (_record == 0 || _intentos < _record) {
      await prefs.setInt('record', _intentos);
      _cargarRecord();
    }
  }

  void _iniciarJuego() {
    setState(() {
      _numeroSecreto = Random().nextInt(_maxNumero) + 1;
      _intentos = 0;
      _intentosRestantes = _modoDificil ? 4 : 7;
      _maxIntentos = _intentosRestantes;
      _mensaje =
          _mensajesIniciales[Random().nextInt(_mensajesIniciales.length)];
      _juegoTerminado = false;
      _juegoPerdido = false;
      _usoPista = false;
      _historial.clear();
      _controller.clear();
    });

    _focusNode.requestFocus();
  }

  void _verificarAdivinanza() {
    if (_juegoTerminado || _juegoPerdido) return;

    final int? adivinanza = int.tryParse(_controller.text);
    if (adivinanza == null) return;

    setState(() {
      _intentos++;
      _intentosRestantes--;
      _historial.add(adivinanza);
      _controller.clear();

      if (adivinanza == _numeroSecreto) {
        _mensaje = '¡Esooo! Lo lograste en $_intentos intentos 🎉';
        _juegoTerminado = true;
        _guardarRecord();
      } else if (_intentosRestantes == 0) {
        _mensaje = 'Nooo, paila 😅 el número era $_numeroSecreto';
        _juegoPerdido = true;
      } else if (adivinanza < _numeroSecreto) {
        _mensaje = '⬆️ Súbale más';
      } else {
        _mensaje = '⬇️ Bájele más';
      }
    });

    _focusNode.requestFocus();
  }

  Color _colorProgreso() {
    if (_intentosRestantes > _maxIntentos * 0.6) return Colors.green;
    if (_intentosRestantes > _maxIntentos * 0.3) return Colors.orange;
    return Colors.red;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Adivina el Número'),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.deepPurple.shade100,
              Colors.white,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Text(
              _mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: _intentosRestantes / _maxIntentos,
              minHeight: 10,
              color: _colorProgreso(),
              backgroundColor: Colors.grey.shade300,
            ),
            const SizedBox(height: 10),
            Text('Intentos restantes: $_intentosRestantes'),
            Text('🏆 Récord: $_record intentos'),
            const SizedBox(height: 10),
            SwitchListTile(
              title: const Text("Modo Difícil (1-200 / 4 intentos)"),
              value: _modoDificil,
              onChanged: (value) {
                setState(() {
                  _modoDificil = value;
                  _maxNumero = value ? 200 : 50;
                });
                _iniciarJuego();
              },
            ),
            TextField(
              controller: _controller,
              focusNode: _focusNode,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: false),
              textAlign: TextAlign.center,
              onSubmitted: (_) => _verificarAdivinanza(),
              decoration: InputDecoration(
                hintText: 'Escriba un número (1-$_maxNumero)',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _verificarAdivinanza,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Probar número',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 5),
            OutlinedButton.icon(
              onPressed: (_usoPista || _juegoTerminado || _juegoPerdido)
                  ? null
                  : () {
                      setState(() {
                        _usoPista = true;
                        _intentosRestantes--;
                        _mensaje = _numeroSecreto % 2 == 0
                            ? '💡 Ojo, es PAR'
                            : '💡 Ojo, es IMPAR';
                      });
                    },
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.lightbulb, color: Colors.white),
              label: const Text(
                'Pista',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 5),
            ElevatedButton.icon(
              onPressed: _iniciarJuego,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple.shade400,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text(
                'Nuevo Juego',
                style: TextStyle(color: Colors.white),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _historial.length,
                itemBuilder: (context, index) {
                  final n = _historial[index];
                  Color color = n < _numeroSecreto
                      ? Colors.blue
                      : n > _numeroSecreto
                          ? Colors.red
                          : Colors.green;
                  return Text(
                    "Intento: $n",
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  );
                },
              ),
            ),
            const Text(
              "By: Jhon Elmer",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
