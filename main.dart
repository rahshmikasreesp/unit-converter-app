
import 'package:flutter/material.dart';

const Map<String, double> lengthUnits = {
  'Meter': 1.0,
  'Kilometer': 1000.0,
  'Centimeter': 0.01,
  'Mile': 1609.344,
};

const Map<String, double> weightUnits = {
  'Gram': 1.0,
  'Kilogram': 1000.0,
  'Pound': 453.59237,
};

double convert(double value, String from, String to,
    Map<String, double> units) {
  final base = value * units[from]!;
  return base / units[to]!;
}

double convertTemperature(double value, String from, String to) {
  double celsius;

  if (from == 'Fahrenheit') {
    celsius = (value - 32) * 5 / 9;
  } else if (from == 'Kelvin') {
    celsius = value - 273.15;
  } else {
    celsius = value;
  }

  if (to == 'Fahrenheit') return celsius * 9 / 5 + 32;
  if (to == 'Kelvin') return celsius + 273.15;
  return celsius;
}

void main() {
  assert((convert(1, 'Kilometer', 'Meter', lengthUnits) - 1000).abs() < 0.0001);
  assert((convert(1, 'Kilogram', 'Gram', weightUnits) - 1000).abs() < 0.0001);
  assert((convertTemperature(100, 'Celsius', 'Fahrenheit') - 212).abs() < 0.0001);

  runApp(const UnitConverterApp());
}

class UnitConverterApp extends StatelessWidget {
  const UnitConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Unit Converter',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unit Converter')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Choose Your Converter',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 25),
            _menuCard(context, 'Length', Icons.straighten, lengthUnits),
            _menuCard(context, 'Weight', Icons.scale, weightUnits),
            _menuCard(context, 'Temperature', Icons.thermostat, null),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(BuildContext context, String title, IconData icon,
      Map<String, double>? units) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.deepPurple, size: 32),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ConverterPage(title: title, units: units),
            ),
          );
        },
      ),
    );
  }
}

class ConverterPage extends StatefulWidget {
  final String title;
  final Map<String, double>? units;

  const ConverterPage({super.key, required this.title, this.units});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final TextEditingController controller = TextEditingController();
  late List<String> unitNames;
  String? fromUnit;
  String? toUnit;
  String result = '';
  String? error;

  @override
  void initState() {
    super.initState();
    unitNames = widget.units?.keys.toList() ??
        ['Celsius', 'Fahrenheit', 'Kelvin'];
    fromUnit = unitNames.first;
    toUnit = unitNames[1];
  }

  void calculate() {
    final value = double.tryParse(controller.text.trim());

    setState(() {
      if (value == null) {
        result = '';
        error = 'Please enter a valid number';
        return;
      }

      error = null;
      final answer = widget.units != null
          ? convert(value, fromUnit!, toUnit!, widget.units!)
          : convertTemperature(value, fromUnit!, toUnit!);

      result = '${answer.toStringAsFixed(4)} $toUnit';
    });
  }

  void swapUnits() {
    setState(() {
      final temp = fromUnit;
      fromUnit = toUnit;
      toUnit = temp;
      calculate();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.title} Converter')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(
                labelText: 'Enter Value',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: fromUnit,
              decoration: const InputDecoration(labelText: 'From'),
              items: unitNames.map((unit) => DropdownMenuItem(
                value: unit,
                child: Text(unit),
              )).toList(),
              onChanged: (value) => setState(() => fromUnit = value),
            ),
            IconButton(
              onPressed: swapUnits,
              icon: const Icon(Icons.swap_vert, size: 32),
            ),
            DropdownButtonFormField<String>(
              value: toUnit,
              decoration: const InputDecoration(labelText: 'To'),
              items: unitNames.map((unit) => DropdownMenuItem(
                value: unit,
                child: Text(unit),
              )).toList(),
              onChanged: (value) => setState(() => toUnit = value),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: calculate,
              child: const Text('Convert'),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(error!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 15),
            Text(
              result,
              style: const TextStyle(
                fontSize: 22,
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
