import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculator',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF111315),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF8A00),
          surface: Color(0xFF1B1E20),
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
  static const Color _orange = Color(0xFFFF8A00);
  static const Color _green = Color(0xFF39C879);
  static const List<List<String>> _keyRows = [
    ['AC', '±', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['0', '.', '='],
  ];

  String _expression = '';
  String _result = '';
  bool _hasResult = false;
  final List<_CalculationHistoryEntry> _history = [];

  void _onKeyPressed(String key) {
    if (key == 'AC') {
      setState(_clearCalculation);
      return;
    }

    if (key == '=') {
      _calculate();
      return;
    }

    setState(() {
      if (_hasResult) {
        if (_isOperator(key)) {
          _expression = _result;
        } else if (key == '±' || key == '%') {
          _expression = _result;
        } else if (_isDigitOrDecimal(key) || key == '.') {
          _expression = '';
        }
      }

      switch (key) {
        case '±':
          _toggleSign();
        case '%':
          if (_expression.isNotEmpty && RegExp(r'\d$').hasMatch(_expression)) {
            _expression += '%';
          }
        case '.':
          _appendDecimalPoint();
        default:
          if (_isOperator(key)) {
            _appendOperator(_operatorForExpression(key));
          } else if (_isDigitOrDecimal(key)) {
            _expression += key;
          }
      }

      _result = '';
      _hasResult = false;
    });
  }

  void _clearCalculation() {
    _expression = '';
    _result = '';
    _hasResult = false;
  }

  bool _isOperator(String key) => const ['÷', '×', '-', '+'].contains(key);

  String _operatorForExpression(String key) {
    return switch (key) {
      '÷' => '/',
      '×' => '*',
      _ => key,
    };
  }

  bool _isDigitOrDecimal(String value) => RegExp(r'^\d$').hasMatch(value);

  void _appendOperator(String operator) {
    if (_expression.isEmpty) {
      if (operator == '-') _expression = operator;
      return;
    }

    if (RegExp(r'[+\-*/]$').hasMatch(_expression)) {
      _expression = _expression.substring(0, _expression.length - 1);
    }
    if (_expression.isNotEmpty) _expression += operator;
  }

  void _appendDecimalPoint() {
    if (_expression.endsWith('%')) return;
    final currentNumber =
        RegExp(r'(\d*\.?\d*)$').firstMatch(_expression)?.group(0) ?? '';
    if (currentNumber.contains('.')) return;
    if (_expression.isEmpty || RegExp(r'[+\-*/]$').hasMatch(_expression)) {
      _expression += '0.';
    } else {
      _expression += '.';
    }
  }

  void _toggleSign() {
    final match = RegExp(r'\d+(?:\.\d*)?$').firstMatch(_expression);
    if (match == null) {
      if (_expression == '-' || RegExp(r'[+\-*/]-$').hasMatch(_expression)) {
        _expression = _expression.substring(0, _expression.length - 1);
        return;
      }
      if (_expression.isEmpty || RegExp(r'[+*/-]$').hasMatch(_expression)) {
        _expression += '-';
      }
      return;
    }

    final signIndex = match.start - 1;
    final hasUnaryMinus =
        signIndex >= 0 &&
        _expression[signIndex] == '-' &&
        (signIndex == 0 ||
            RegExp(r'[+*/(]').hasMatch(_expression[signIndex - 1]));

    if (hasUnaryMinus) {
      _expression =
          _expression.substring(0, signIndex) +
          _expression.substring(match.start);
    } else {
      _expression =
          '${_expression.substring(0, match.start)}-${_expression.substring(match.start)}';
    }
  }

  Future<void> _calculate() async {
    if (_expression.trim().isEmpty ||
        RegExp(r'[+\-*/.]$').hasMatch(_expression)) {
      _showCalculationError('Masukkan ekspresi yang lengkap terlebih dahulu.');
      return;
    }

    try {
      final normalizedExpression = _expression.replaceAll('%', '/100');
      final parsedExpression = GrammarParser().parse(normalizedExpression);
      final value = RealEvaluator().evaluate(parsedExpression);

      if (!value.isFinite) {
        _showCalculationError('Hasil perhitungan tidak valid.');
        return;
      }

      final formattedResult = _formatResult(value);
      final expression = _expression;
      final paymentConfirmed = await _showPaymentDialog();
      if (paymentConfirmed != true || !mounted) return;

      setState(() {
        _result = formattedResult;
        _hasResult = true;
        _history.insert(
          0,
          _CalculationHistoryEntry(
            expression: expression,
            result: formattedResult,
          ),
        );
      });
    } on FormatException {
      _showCalculationError(
        'Ekspresi tidak valid. Periksa kembali input Anda.',
      );
    } on ArgumentError {
      _showCalculationError(
        'Ekspresi tidak valid. Periksa kembali input Anda.',
      );
    }
  }

  Future<bool?> _showPaymentDialog() {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF25292B),
        title: const Center(child: Text('Scan QRIS (Rp 500)')),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_2, size: 180, color: Colors.white),
            SizedBox(height: 8),
            Text(
              'Pindai kode QR untuk melanjutkan',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFFB8BFC2)),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: _orange,
                foregroundColor: Colors.white,
              ),
              child: const Text('Simulasikan Bayar Berhasil'),
            ),
          ),
        ],
      ),
    );
  }

  String _formatResult(num value) {
    if (value == value.roundToDouble()) return value.toInt().toString();

    final output = value.toStringAsPrecision(10);
    if (output.contains('e')) return value.toString();
    return output
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  String _displayExpression(String expression) {
    final spacedExpression = expression.replaceAllMapped(
      RegExp(r'(?<=[\d%])([+\-*/])(?=[+\-]?\d)'),
      (match) => ' ${match[1]} ',
    );
    return spacedExpression.replaceAll('*', '×').replaceAll('/', '÷');
  }

  void _showCalculationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _openHistory() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1B1E20),
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.65,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'History',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close history',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _history.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada perhitungan',
                          style: TextStyle(color: Color(0xFF9BA0A3)),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: _history.length,
                        separatorBuilder: (context, index) =>
                            const Divider(color: Color(0xFF34383A)),
                        itemBuilder: (context, index) {
                          final entry = _history[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              _displayExpression(entry.expression),
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: Color(0xFFB8BFC2),
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              '= ${entry.result}',
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onTap: () {
                              setState(() {
                                _expression = entry.expression;
                                _result = entry.result;
                                _hasResult = true;
                              });
                              Navigator.pop(context);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        title: const Text(
          'Calculator',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'History',
            onPressed: _openHistory,
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            children: [
              Expanded(flex: 4, child: _buildDisplay()),
              const SizedBox(height: 16),
              Expanded(flex: 6, child: _buildKeypad()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF191B1D),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              _expression.isEmpty ? '0' : _displayExpression(_expression),
              key: const ValueKey('calculator-expression'),
              maxLines: 1,
              style: const TextStyle(color: Color(0xFFB8BFC2), fontSize: 25),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Text(
              _result.isEmpty ? ' ' : _result,
              key: const ValueKey('calculator-result'),
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        for (var rowIndex = 0; rowIndex < _keyRows.length; rowIndex++)
          Expanded(
            child: Row(
              children: [
                for (
                  var columnIndex = 0;
                  columnIndex < _keyRows[rowIndex].length;
                  columnIndex++
                )
                  Expanded(
                    flex:
                        rowIndex == _keyRows.length - 1 &&
                            _keyRows[rowIndex][columnIndex] == '0'
                        ? 2
                        : 1,
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: columnIndex == _keyRows[rowIndex].length - 1
                            ? 0
                            : 12,
                        bottom: rowIndex == _keyRows.length - 1 ? 0 : 12,
                      ),
                      child: _CalculatorButton(
                        label:
                            _keyRows[rowIndex][columnIndex] == 'AC' &&
                                _expression.isNotEmpty
                            ? 'C'
                            : _keyRows[rowIndex][columnIndex],
                        onPressed: () =>
                            _onKeyPressed(_keyRows[rowIndex][columnIndex]),
                        variant: _buttonVariant(
                          _keyRows[rowIndex][columnIndex],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  _ButtonVariant _buttonVariant(String key) {
    if (key == '=') return _ButtonVariant.equals;
    if (key == 'AC' || key == '±' || key == '%') {
      return _ButtonVariant.utility;
    }
    if (_isOperator(key)) return _ButtonVariant.operator;
    return _ButtonVariant.number;
  }
}

class _CalculationHistoryEntry {
  const _CalculationHistoryEntry({
    required this.expression,
    required this.result,
  });

  final String expression;
  final String result;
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
      _ButtonVariant.number => (const Color(0xFF25282A), Colors.white),
      _ButtonVariant.utility ||
      _ButtonVariant.operator => (_CalculatorPageState._orange, Colors.white),
      _ButtonVariant.equals => (
        _CalculatorPageState._green,
        const Color(0xFF102019),
      ),
    };

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: foreground,
              fontSize: label.length > 1 ? 20 : 25,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
