import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class Subscription {
  final String id;
  final String name;
  final double amount;
  final String cycle;
  final String category;
  final DateTime createdAt;

  Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.cycle,
    required this.category,
    required this.createdAt,
  });

  String get formattedDate =>
      '${createdAt.day}/${createdAt.month}/${createdAt.year}';
}

class SubscriptionTab extends StatefulWidget {
  const SubscriptionTab({super.key});

  @override
  State<SubscriptionTab> createState() => _SubscriptionTabState();
}

class _SubscriptionTabState extends State<SubscriptionTab>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  final List<Subscription> _subscriptions = [];

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _selectedCycle = 'Monthly';
  String _selectedCategory = 'Entertainment';

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: _animCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeInOut)));
    _scaleAnim = Tween<double>(begin: 0.95, end: 1.0).animate(CurvedAnimation(
        parent: _animCtrl,
        curve: const Interval(0.3, 1.0, curve: Curves.elasticOut)));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _addSubscription() {
    _nameCtrl.clear();
    _amountCtrl.clear();
    _selectedCycle = 'Monthly';
    _selectedCategory = 'Entertainment';

    showDialog(
      context: context,
      builder: (_) =>
          StatefulBuilder(builder: (ctx, setDS) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      const Color(0xFF1A1A2E).withOpacity(0.9),
                      const Color(0xFF0A0A2A).withOpacity(0.9),
                    ]),
                    borderRadius: BorderRadius.circular(24),
                    border:
                    Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("ADD SUBSCRIPTION",
                              style: GoogleFonts.orbitron(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.tealAccent,
                                  letterSpacing: 1.5)),
                          const SizedBox(height: 20),
                          _subField(_nameCtrl, 'SERVICE NAME',
                              hint: 'Netflix, Spotify…'),
                          const SizedBox(height: 14),
                          _subDropdown(
                            label: 'CATEGORY',
                            value: _selectedCategory,
                            items: [
                              'Entertainment',
                              'Software',
                              'Utilities',
                              'Fitness',
                              'Education',
                              'Other'
                            ],
                            onChanged: (v) =>
                                setDS(() => _selectedCategory = v!),
                          ),
                          const SizedBox(height: 14),
                          _subField(_amountCtrl, 'AMOUNT',
                              hint: '0.00',
                              keyboardType: TextInputType.number,
                              prefix: '\$ '),
                          const SizedBox(height: 14),
                          _subDropdown(
                            label: 'BILLING CYCLE',
                            value: _selectedCycle,
                            items: ['Monthly', 'Quarterly', 'Yearly'],
                            onChanged: (v) =>
                                setDS(() => _selectedCycle = v!),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("CANCEL",
                                    style:
                                    TextStyle(color: Colors.white70)),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.tealAccent,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(12))),
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    HapticFeedback.mediumImpact();
                                    setState(() {
                                      _subscriptions.add(Subscription(
                                        id: DateTime.now()
                                            .millisecondsSinceEpoch
                                            .toString(),
                                        name: _nameCtrl.text,
                                        amount: double.tryParse(
                                            _amountCtrl.text) ??
                                            0,
                                        cycle: _selectedCycle,
                                        category: _selectedCategory,
                                        createdAt: DateTime.now(),
                                      ));
                                    });
                                    Navigator.pop(ctx);
                                  }
                                },
                                child: Text("ADD",
                                    style: GoogleFonts.orbitron(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )),
    );
  }

  Widget _subField(
      TextEditingController ctrl,
      String label, {
        String hint = '',
        TextInputType keyboardType = TextInputType.text,
        String? prefix,
      }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.exo2(color: Colors.white70, fontSize: 12)),
      const SizedBox(height: 6),
      TextFormField(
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
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        validator: (v) => v?.isEmpty ?? true ? "Required" : null,
      ),
    ]);
  }

  Widget _subDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: GoogleFonts.exo2(color: Colors.white70, fontSize: 12)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        value: value,
        dropdownColor: const Color(0xFF1A1A2E),
        style: GoogleFonts.exo2(color: Colors.white),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white.withOpacity(0.05),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      ),
    ]);
  }

  Widget _categoryIcon(String c) {
    final icons = {
      'Entertainment': FontAwesomeIcons.film,
      'Software': FontAwesomeIcons.laptopCode,
      'Utilities': FontAwesomeIcons.lightbulb,
      'Fitness': FontAwesomeIcons.dumbbell,
      'Education': FontAwesomeIcons.graduationCap,
    };
    return FaIcon(icons[c] ?? FontAwesomeIcons.circleDot,
        size: 18, color: Colors.tealAccent);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _subscriptions.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const FaIcon(FontAwesomeIcons.circleNotch,
                size: 64, color: Colors.white54),
            const SizedBox(height: 20),
            Text("NO SUBSCRIPTIONS",
                style: GoogleFonts.orbitron(
                    fontSize: 18,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5)),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _addSubscription,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 14)),
              child: Text("ADD SUBSCRIPTION",
                  style: GoogleFonts.orbitron(
                      color: Colors.black,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        itemCount: _subscriptions.length,
        itemBuilder: (ctx, i) {
          final sub = _subscriptions[i];
          return Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            child: Dismissible(
              key: Key(sub.id),
              direction: DismissDirection.endToStart,
              background: Container(
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child: const FaIcon(FontAwesomeIcons.trash,
                    color: Colors.red),
              ),
              onDismissed: (_) =>
                  setState(() => _subscriptions.removeAt(i)),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Row(
                  children: [
                    _categoryIcon(sub.category),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sub.name,
                              style: GoogleFonts.orbitron(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(
                            "${sub.category} • \$${sub.amount.toStringAsFixed(2)}/${sub.cycle}",
                            style: GoogleFonts.exo2(
                                color: Colors.white70, fontSize: 13),
                          ),
                          Text("Added ${sub.formattedDate}",
                              style: GoogleFonts.exo2(
                                  color: Colors.white54,
                                  fontSize: 11)),
                        ],
                      ),
                    ),
                    const FaIcon(FontAwesomeIcons.chevronRight,
                        color: Colors.white54, size: 14),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addSubscription,
        backgroundColor: Colors.tealAccent,
        child: const FaIcon(FontAwesomeIcons.plus,
            color: Colors.black, size: 22),
      ),
    );
  }
}