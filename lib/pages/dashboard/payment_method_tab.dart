import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class PaymentMethod {
  final String id;
  final String name;
  final String cardType;
  final String lastFour;

  PaymentMethod({
    required this.id,
    required this.name,
    required this.cardType,
    required this.lastFour,
  });
}

class PaymentMethodTab extends StatefulWidget {
  const PaymentMethodTab({super.key});

  @override
  State<PaymentMethodTab> createState() => _PaymentMethodTabState();
}

class _PaymentMethodTabState extends State<PaymentMethodTab>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  final List<PaymentMethod> _methods = [];

  String _selectedCardType = 'Visa';

  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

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
    super.dispose();
  }

  void _addPaymentMethod() {
    final nameCtrl = TextEditingController();
    final cardNumCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    _selectedCardType = 'Visa';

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
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("ADD PAYMENT METHOD",
                            style: GoogleFonts.orbitron(
                                fontSize: 20,
                                color: Colors.tealAccent,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5)),
                        const SizedBox(height: 20),

                        // Card preview
                        Container(
                          height: 160,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                                colors: _cardGradient(_selectedCardType)),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Stack(children: [
                            Positioned(
                                top: 16,
                                right: 16,
                                child: _cardIcon(_selectedCardType)),
                            Positioned(
                              bottom: 16,
                              left: 16,
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    cardNumCtrl.text.isEmpty
                                        ? "•••• •••• •••• ••••"
                                        : cardNumCtrl.text,
                                    style: GoogleFonts.orbitron(
                                        color: Colors.white,
                                        fontSize: 14,
                                        letterSpacing: 1.5),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    nameCtrl.text.isEmpty
                                        ? "CARD HOLDER"
                                        : nameCtrl.text.toUpperCase(),
                                    style: GoogleFonts.exo2(
                                        color: Colors.white70,
                                        fontSize: 13),
                                  ),
                                  Text(
                                    expiryCtrl.text.isEmpty
                                        ? "MM/YY"
                                        : expiryCtrl.text,
                                    style: GoogleFonts.exo2(
                                        color: Colors.white70,
                                        fontSize: 13),
                                  ),
                                ],
                              ),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 20),

                        _pmLabel('CARD TYPE'),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _selectedCardType,
                          dropdownColor: const Color(0xFF1A1A2E),
                          style: GoogleFonts.exo2(color: Colors.white),
                          decoration: _dropDeco(),
                          items: [
                            'Visa',
                            'Mastercard',
                            'Amex',
                            'Discover',
                            'PayPal'
                          ]
                              .map((t) => DropdownMenuItem(
                              value: t,
                              child: Row(children: [
                                _cardIcon(t, size: 20),
                                const SizedBox(width: 10),
                                Text(t)
                              ])))
                              .toList(),
                          onChanged: (v) =>
                              setDS(() => _selectedCardType = v!),
                        ),
                        const SizedBox(height: 14),

                        _pmLabel('CARD NUMBER'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: cardNumCtrl,
                          keyboardType: TextInputType.number,
                          style: GoogleFonts.orbitron(color: Colors.white),
                          decoration:
                          _inputDeco('1234 5678 9012 3456'),
                          onChanged: (_) => setDS(() {}),
                        ),
                        const SizedBox(height: 14),

                        Row(children: [
                          Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _pmLabel('EXPIRY DATE'),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: expiryCtrl,
                                    keyboardType: TextInputType.datetime,
                                    style: GoogleFonts.orbitron(
                                        color: Colors.white),
                                    decoration: _inputDeco('MM/YY'),
                                    onChanged: (_) => setDS(() {}),
                                  ),
                                ],
                              )),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _pmLabel('CARD HOLDER'),
                                  const SizedBox(height: 6),
                                  TextField(
                                    controller: nameCtrl,
                                    style: GoogleFonts.orbitron(
                                        color: Colors.white),
                                    decoration: _inputDeco('John Doe'),
                                    onChanged: (_) => setDS(() {}),
                                  ),
                                ],
                              )),
                        ]),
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
                                final name = nameCtrl.text.trim();
                                final num = cardNumCtrl.text.trim();
                                if (name.isNotEmpty && num.isNotEmpty) {
                                  HapticFeedback.mediumImpact();
                                  final last4 = num.length > 4
                                      ? num.substring(num.length - 4)
                                      : num;
                                  setState(() {
                                    _methods.add(PaymentMethod(
                                      id: DateTime.now()
                                          .millisecondsSinceEpoch
                                          .toString(),
                                      name:
                                      "$_selectedCardType •••• $last4",
                                      cardType: _selectedCardType,
                                      lastFour: last4,
                                    ));
                                  });
                                  Navigator.pop(ctx);
                                }
                              },
                              child: Text("ADD CARD",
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
          )),
    );
  }

  Text _pmLabel(String t) =>
      Text(t, style: GoogleFonts.exo2(color: Colors.white70, fontSize: 12));

  InputDecoration _dropDeco() => InputDecoration(
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14));

  InputDecoration _inputDeco(String hint) => InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white30),
      filled: true,
      fillColor: Colors.white.withOpacity(0.05),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.tealAccent, width: 2)),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 14));

  List<Color> _cardGradient(String t) {
    const map = {
      'Visa': [Color(0xFF4364F7), Color(0xFF6FB1FC)],
      'Mastercard': [Color(0xFFEB6D09), Color(0xFFF5AF19)],
      'Amex': [Color(0xFF0070BA), Color(0xFF154284)],
      'Discover': [Color(0xFFEA5B0C), Color(0xFFEBB417)],
      'PayPal': [Color(0xFF003087), Color(0xFF009CDE)],
    };
    return map[t] ?? [const Color(0xFF1A1A2E), const Color(0xFF16213E)];
  }

  Widget _cardIcon(String t, {double size = 32}) {
    const icons = {
      'Visa': FontAwesomeIcons.ccVisa,
      'Mastercard': FontAwesomeIcons.ccMastercard,
      'Amex': FontAwesomeIcons.ccAmex,
      'Discover': FontAwesomeIcons.ccDiscover,
      'PayPal': FontAwesomeIcons.paypal,
    };
    return FaIcon(icons[t] ?? FontAwesomeIcons.creditCard,
        color: Colors.white, size: size);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _methods.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.credit_card_off,
                size: 64, color: Colors.white54),
            const SizedBox(height: 20),
            Text("NO PAYMENT METHODS",
                style: GoogleFonts.orbitron(
                    fontSize: 18,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5)),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _addPaymentMethod,
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 14)),
              child: Text("ADD PAYMENT METHOD",
                  style: GoogleFonts.orbitron(
                      color: Colors.black,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        itemCount: _methods.length,
        itemBuilder: (ctx, i) {
          final m = _methods[i];
          return Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            child: Dismissible(
              key: Key(m.id),
              direction: DismissDirection.endToStart,
              background: Container(
                decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16)),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child:
                const Icon(Icons.delete, color: Colors.red),
              ),
              onDismissed: (_) =>
                  setState(() => _methods.removeAt(i)),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: _cardGradient(m.cardType)),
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
                    _cardIcon(m.cardType, size: 28),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(m.name,
                              style: GoogleFonts.orbitron(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold)),
                          Text("•••• ${m.lastFour}",
                              style: GoogleFonts.exo2(
                                  color: Colors.white70,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios,
                        color: Colors.white70, size: 14),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addPaymentMethod,
        backgroundColor: Colors.tealAccent,
        child: const Icon(Icons.add, color: Colors.black, size: 28),
      ),
    );
  }
}