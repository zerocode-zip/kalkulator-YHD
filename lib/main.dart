import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF101214);
    const surface = Color(0xFF1B1F22);
    const accent = Color(0xFF62E6B5);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kalkulator',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: background,
        colorScheme: const ColorScheme.dark(
          primary: accent,
          surface: surface,
        ),
        useMaterial3: true,
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  static const Color _accent = Color(0xFF62E6B5);

  String _expression = '';
  String _result = '';
  bool _hasResult = false;

  static const List<List<String>> _keyRows = [
    ['AC', '⌫', '%', '/'],
    ['7', '8', '9', '*'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['00', '0', '.', '='],
  ];

  void _onKeyPressed(String key) {
    if (key == 'AC') {
      setState(() {
        _expression = '';
        _result = '';
        _hasResult = false;
      });
      return;
    }

    if (key == '⌫') {
      setState(() {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
        _result = '';
        _hasResult = false;
      });
      return;
    }

    if (key == '=') {
      _calculate();
      return;
    }

    setState(() {
      if (_hasResult && _isDigitOrDecimal(key)) {
        _expression = '';
      }
      _expression += key;
      _result = '';
      _hasResult = false;
    });
  }

  bool _isDigitOrDecimal(String value) {
    return RegExp(r'^\d+$').hasMatch(value) || value == '.';
  }

  Future<void> _calculate() async {
    if (_expression.trim().isEmpty) {
      _showCalculationError('Masukkan angka dan operasi terlebih dahulu.');
      return;
    }

    final paymentConfirmed = await _showPaymentDialog();
    if (paymentConfirmed != true || !mounted) {
      return;
    }

    try {
      final normalizedExpression = _expression.replaceAllMapped(
        RegExp(r'(\d+(?:\.\d+)?)%'),
        (match) => '(${match[1]}/100)',
      );
      final parsedExpression = GrammarParser().parse(normalizedExpression);
      final value = RealEvaluator().evaluate(parsedExpression);

      if (!value.isFinite) {
        _showCalculationError('Hasil perhitungan tidak valid.');
        return;
      }

      setState(() {
        _result = _formatResult(value);
        _hasResult = true;
      });
    } on FormatException {
      _showCalculationError('Ekspresi tidak valid. Periksa kembali input Anda.');
    } on ArgumentError {
      _showCalculationError('Ekspresi tidak valid. Periksa kembali input Anda.');
    }
  }

  String _formatResult(num value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value
        .toStringAsPrecision(10)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  void _showCalculationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<bool?> _showPaymentDialog() async {
    return await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF252A2D),
        title: const Center(child: Text('Scan QRIS (Rp 500)')),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_2, size: 200),
            SizedBox(height: 8),
            Text(
              'Pindai kode QR untuk melanjutkan',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFB8C0C2)),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: _accent,
              foregroundColor: const Color(0xFF102019),
            ),
            child: const Text('Simulasikan Bayar Berhasil'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              Expanded(
                flex: 4,
                child: _buildDisplay(),
              ),
              const SizedBox(height: 16),
              Expanded(
                flex: 6,
                child: _buildKeypad(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.calculate_outlined, color: _accent),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kalkulator',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 2),
              Text(
                'Kalkulator sederhana',
                style: TextStyle(color: Color(0xFF92999D), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF171A1C),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF252A2D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                _expression.isEmpty ? '0' : _expression,
                key: const ValueKey('calculator-expression'),
                maxLines: 1,
                style: const TextStyle(
                  color: Color(0xFFB8C0C2),
                  fontSize: 25,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              _result.isEmpty ? 'Siap menghitung' : '= $_result',
              key: const ValueKey('calculator-result'),
              maxLines: 1,
              style: TextStyle(
                color: _result.isEmpty ? const Color(0xFF626B6F) : _accent,
                fontSize: _result.isEmpty ? 15 : 34,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = (constraints.maxWidth - 36) / 4;
        final buttonHeight = (constraints.maxHeight - 48) / 5;
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _keyRows.length * _keyRows.first.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: buttonWidth / buttonHeight,
          ),
          itemBuilder: (context, index) {
            final row = index ~/ 4;
            final column = index % 4;
            final key = _keyRows[row][column];
            return _CalculatorButton(
              label: key,
              onPressed: () => _onKeyPressed(key),
              variant: _buttonVariant(key),
            );
          },
        );
      },
    );
  }

  _ButtonVariant _buttonVariant(String key) {
    if (key == '=') return _ButtonVariant.equals;
    if (key == 'AC' || key == '⌫' || key == '%') {
      return _ButtonVariant.utility;
    }
    if (const ['/', '*', '-', '+'].contains(key)) {
      return _ButtonVariant.operator;
    }
    return _ButtonVariant.number;
  }
}

enum _ButtonVariant { number, utility, operator, equals }

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({
    required this.label,
    required this.onPressed,
    required this.variant,
  });

  final String label;
  final VoidCallback onPressed;
  final _ButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (variant) {
      _ButtonVariant.number => (
          const Color(0xFF1E2326),
          Colors.white,
        ),
      _ButtonVariant.utility => (
          const Color(0xFF292F32),
          const Color(0xFF62E6B5),
        ),
      _ButtonVariant.operator => (
          const Color(0xFF20332E),
          const Color(0xFF62E6B5),
        ),
      _ButtonVariant.equals => (
          const Color(0xFF62E6B5),
          const Color(0xFF102019),
        ),
    };

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Center(
          child: label == '⌫'
              ? Icon(Icons.backspace_outlined, color: foreground, size: 22)
              : Text(
                  label,
                  style: TextStyle(
                    color: foreground,
                    fontSize: label.length > 1 ? 17 : 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
