import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class Budget {
  final String category;
  final double limit;
  double used;

  Budget({required this.category, required this.limit, this.used = 0});
}

class BudgetTab extends StatefulWidget {
  const BudgetTab({super.key});

  @override
  State<BudgetTab> createState() => _BudgetTabState();
}

class _BudgetTabState extends State<BudgetTab>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  final List<Budget> _budgets = [];

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.0, 0.5, curve: Curves.easeInOut)));
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
        CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.3, 1.0, curve: Curves.elasticOut)));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showBudgetDialog({int? editIndex}) {
    final existing = editIndex != null ? _budgets[editIndex] : null;
    final categoryCtrl =
    TextEditingController(text: existing?.category ?? '');
    final limitCtrl =
    TextEditingController(text: existing?.limit.toString() ?? '');
    final usedCtrl =
    TextEditingController(text: existing?.used.toString() ?? '0');

    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF1A1A2E), Color(0xFF0A0A2A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing != null ? "Edit Budget" : "Create New Budget",
                    style: GoogleFonts.orbitron(
                        fontSize: 20,
                        color: Colors.tealAccent,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  _dialogField(categoryCtrl, 'Category Name',
                      hint: 'e.g. Groceries'),
                  const SizedBox(height: 16),
                  _dialogField(limitCtrl, 'Budget Limit',
                      hint: '0.00',
                      keyboardType: TextInputType.number,
                      prefix: '\$ '),
                  if (existing != null) ...[
                    const SizedBox(height: 16),
                    _dialogField(usedCtrl, 'Amount Used',
                        hint: '0.00',
                        keyboardType: TextInputType.number,
                        prefix: '\$ '),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel",
                            style: TextStyle(color: Colors.white70)),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.tealAccent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          final cat = categoryCtrl.text.trim();
                          final lim =
                              double.tryParse(limitCtrl.text.trim()) ?? 0;
                          final used =
                              double.tryParse(usedCtrl.text.trim()) ?? 0;
                          if (cat.isNotEmpty && lim > 0) {
                            setState(() {
                              if (editIndex != null) {
                                _budgets[editIndex] = Budget(
                                    category: cat, limit: lim, used: used);
                              } else {
                                _budgets.add(
                                    Budget(category: cat, limit: lim));
                              }
                            });
                            Navigator.pop(context);
                          }
                        },
                        child: Text(
                          existing != null ? "Save Changes" : "Create",
                          style: GoogleFonts.orbitron(
                              color: Colors.black,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dialogField(
      TextEditingController ctrl,
      String label, {
        String hint = '',
        TextInputType keyboardType = TextInputType.text,
        String? prefix,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.exo2(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          style: GoogleFonts.exo2(color: Colors.white),
          decoration: InputDecoration(
            prefixText: prefix,
            prefixStyle: const TextStyle(color: Colors.tealAccent),
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white30),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                const BorderSide(color: Colors.tealAccent, width: 2)),
            contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _budgets.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pie_chart_outline,
                size: 64, color: Colors.white.withOpacity(0.3)),
            const SizedBox(height: 20),
            Text("No Budgets Yet",
                style: GoogleFonts.orbitron(
                    fontSize: 22,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => _showBudgetDialog(),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 14)),
              child: Text("Create Budget",
                  style: GoogleFonts.orbitron(
                      color: Colors.black,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        itemCount: _budgets.length,
        itemBuilder: (context, index) {
          final budget = _budgets[index];
          final pct = (budget.used / budget.limit).clamp(0.0, 1.0);
          final over = budget.used > budget.limit;

          return Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Dismissible(
              key: Key(budget.category + index.toString()),
              direction: DismissDirection.endToStart,
              background: Container(
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child: const Icon(Icons.delete_forever,
                    color: Colors.red),
              ),
              onDismissed: (_) =>
                  setState(() => _budgets.removeAt(index)),
              child: GestureDetector(
                onTap: () => _showBudgetDialog(editIndex: index),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: over
                          ? Colors.red.withOpacity(0.3)
                          : Colors.tealAccent.withOpacity(0.1),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(budget.category,
                              style: GoogleFonts.orbitron(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          const Icon(Icons.edit,
                              color: Colors.white54, size: 16),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          _statCol("Limit",
                              "\$${budget.limit.toStringAsFixed(2)}"),
                          _statCol(
                              "Used",
                              "\$${budget.used.toStringAsFixed(2)}",
                              color:
                              over ? Colors.redAccent : null),
                          _statCol(
                              "Remaining",
                              "\$${(budget.limit - budget.used).toStringAsFixed(2)}",
                              color: over
                                  ? Colors.redAccent
                                  : Colors.tealAccent),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LinearPercentIndicator(
                        lineHeight: 10,
                        percent: pct,
                        backgroundColor:
                        Colors.grey.withOpacity(0.2),
                        progressColor: over
                            ? Colors.redAccent
                            : Colors.tealAccent,
                        barRadius: const Radius.circular(4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBudgetDialog(),
        backgroundColor: Colors.tealAccent,
        child: const Icon(Icons.add, color: Colors.black, size: 28),
      ),
    );
  }

  Widget _statCol(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.exo2(color: Colors.white70, fontSize: 11)),
        Text(value,
            style: GoogleFonts.orbitron(
                color: color ?? Colors.white, fontSize: 14)),
      ],
    );
  }
}