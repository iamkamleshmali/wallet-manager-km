import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/glass_widgets.dart';

class CalcBoxScreen extends StatefulWidget {
  const CalcBoxScreen({super.key});

  @override
  State<CalcBoxScreen> createState() => _CalcBoxScreenState();
}

class _CalcBoxScreenState extends State<CalcBoxScreen> {
  String _input = '';
  String _result = '0';
  final List<String> _history = [];

  static const List<List<String>> _keys = [
    ['AC', 'DEL', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '-'],
    ['1', '2', '3', '+'],
    ['00', '0', '.', '='],
  ];

  void _onKey(String key) {
    HapticFeedback.lightImpact();
    setState(() {
      if (key == 'AC') {
        _input = '';
        _result = '0';
      } else if (key == 'DEL') {
        if (_input.isNotEmpty) {
          _input = _input.substring(0, _input.length - 1);
        }
      } else if (key == '=') {
        _calculate();
      } else if (key == '%') {
        if (_input.isEmpty && _result != '0' && _result != 'Error') {
          final v = double.tryParse(_result);
          if (v != null) _result = _formatNumber(v / 100);
        } else if (_input.isNotEmpty) {
          _input = '$_input%';
        }
      } else if (['+', '-', '×', '÷'].contains(key)) {
        if (_input.isEmpty && _result != '0' && _result != 'Error') {
          _input = _result + key;
        } else if (_input.isNotEmpty) {
          final last = _input[_input.length - 1];
          if (['+', '-', '×', '÷'].contains(last)) {
            _input = _input.substring(0, _input.length - 1) + key;
          } else {
            _input += key;
          }
        }
      } else {
        if (key == '.' && _currentNumberToken().contains('.')) return;
        _input += key;
      }
    });
  }

  String _currentNumberToken() {
    final parts = _input.split(RegExp(r'[\+\-×÷]'));
    return parts.isEmpty ? '' : parts.last;
  }

  void _calculate() {
    if (_input.isEmpty) return;
    try {
      final sanitized = _input
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAllMapped(
            RegExp(r'(\d+(\.\d+)?)%'),
            (m) => '(${m[1]}/100)',
          );
      final value = _evaluateExpression(sanitized);
      if (value.isNaN || value.isInfinite) {
        _result = 'Error';
        return;
      }
      final res = _formatNumber(value);
      _history.insert(0, '$_input = $res');
      _result = res;
      _input = '';
    } catch (_) {
      _result = 'Error';
    }
  }

  double _evaluateExpression(String raw) {
    final exp = raw.replaceAll(' ', '');
    // Expand simple (number/100) percent tokens first
    final expanded = exp.replaceAllMapped(
      RegExp(r'\((\d+(?:\.\d+)?)/100\)'),
      (m) => (double.parse(m[1]!) / 100).toString(),
    );

    final tokens = RegExp(r'(\d+(?:\.\d+)?|[\+\-\*/])')
        .allMatches(expanded)
        .map((m) => m.group(0)!)
        .toList();
    if (tokens.isEmpty) return 0;

    // Shunting / precedence pass: handle * and / first
    final List<double> values = [];
    final List<String> ops = [];

    double current = double.parse(tokens[0]);
    for (int i = 1; i + 1 < tokens.length; i += 2) {
      final op = tokens[i];
      final next = double.parse(tokens[i + 1]);
      if (op == '*') {
        current *= next;
      } else if (op == '/') {
        if (next == 0) return double.nan;
        current /= next;
      } else {
        values.add(current);
        ops.add(op);
        current = next;
      }
    }
    values.add(current);

    double total = values[0];
    for (int i = 0; i < ops.length; i++) {
      if (ops[i] == '+') total += values[i + 1];
      if (ops[i] == '-') total -= values[i + 1];
    }
    return total;
  }

  String _formatNumber(double val) {
    var s = val.toStringAsFixed(4);
    s = s.replaceFirst(RegExp(r'\.?0+$'), '');
    return s.isEmpty || s == '-0' ? '0' : s;
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.darkCard,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Calculation History',
                    style: TextStyle(
                      color: AppColors.textPrimaryDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (_history.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        setState(() => _history.clear());
                        Navigator.pop(context);
                      },
                      child: const Text('Clear', style: TextStyle(color: AppColors.expense)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (_history.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Text(
                      'No calculations yet',
                      style: TextStyle(color: AppColors.textSecondaryDark),
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 260),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _history.length,
                    separatorBuilder: (_, __) => const Divider(color: AppColors.darkDivider, height: 1),
                    itemBuilder: (_, index) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _history[index],
                        style: const TextStyle(
                          color: AppColors.textPrimaryDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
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
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        title: const Text('CalcBox'),
        actions: [
          IconButton(
            tooltip: 'History',
            icon: const Icon(Icons.history_rounded),
            onPressed: _showHistory,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Text(
                          _input.isEmpty ? ' ' : _input,
                          style: const TextStyle(
                            color: AppColors.textSecondaryDark,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Text(
                          _result,
                          style: const TextStyle(
                            color: AppColors.textPrimaryDark,
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.2,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(
                children: _keys.map((row) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: row.map((k) {
                        final isEquals = k == '=';
                        final isOp = ['÷', '×', '-', '+', '%'].contains(k);
                        final isClear = k == 'AC' || k == 'DEL';

                        Color bg = Colors.white.withValues(alpha: 0.06);
                        Color fg = AppColors.textPrimaryDark;
                        if (isEquals) {
                          bg = AppColors.accentSky;
                          fg = const Color(0xFF060911);
                        } else if (isOp) {
                          bg = AppColors.accentIndigo.withValues(alpha: 0.18);
                          fg = AppColors.accentIndigo;
                        } else if (isClear) {
                          bg = AppColors.expense.withValues(alpha: 0.15);
                          fg = AppColors.expense;
                        }

                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Material(
                              color: bg,
                              borderRadius: BorderRadius.circular(20),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () => _onKey(k),
                                child: Container(
                                  height: 62,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isEquals
                                          ? AppColors.accentSky
                                          : Colors.white.withValues(alpha: 0.08),
                                    ),
                                  ),
                                  child: k == 'DEL'
                                      ? Icon(Icons.backspace_outlined, color: fg, size: 22)
                                      : Text(
                                          k,
                                          style: TextStyle(
                                            color: fg,
                                            fontSize: 22,
                                            fontWeight: FontWeight.w700,
                                            fontFeatures: const [FontFeature.tabularFigures()],
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
