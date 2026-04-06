import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class Transaction {
  final String id;
  final String description;
  final double amount;
  final String type;
  final String category;
  final DateTime date;

  Transaction({
    required this.id,
    required this.description,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });
}

class TransactionTab extends StatefulWidget {
  const TransactionTab({super.key});

  @override
  State<TransactionTab> createState() => _TransactionTabState();
}

class _TransactionTabState extends State<TransactionTab>
    with AutomaticKeepAliveClientMixin {

  @override
  bool get wantKeepAlive => true;

  final List<Transaction> _transactions = [];

  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedType = 'Expense';
  String _selectedCategory = 'Other';

  @override
  void dispose() {
    _descController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _addTransaction() {
    _descController.clear();
    _amountController.clear();
    _selectedType = 'Expense';
    _selectedCategory = 'Other';

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1A1A2E), Color(0xFF0A0A2A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Add Transaction',
                          style: GoogleFonts.orbitron(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.tealAccent)),
                      const SizedBox(height: 16),
                      _buildTextField(_descController, 'Description'),
                      const SizedBox(height: 12),
                      _buildTextField(_amountController, 'Amount',
                          keyboardType: TextInputType.number),
                      const SizedBox(height: 12),
                      _buildDropdown(
                        value: _selectedType,
                        label: 'Type',
                        items: ['Expense', 'Income'],
                        onChanged: (val) =>
                            setDialogState(() => _selectedType = val!),
                      ),
                      const SizedBox(height: 12),
                      _buildDropdown(
                        value: _selectedCategory,
                        label: 'Category',
                        items: ['Food', 'Transport', 'Entertainment', 'Other'],
                        onChanged: (val) =>
                            setDialogState(() => _selectedCategory = val!),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancel",
                                style: TextStyle(color: Colors.white70)),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.tealAccent),
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                HapticFeedback.lightImpact();
                                setState(() {
                                  _transactions.add(Transaction(
                                    id: DateTime.now()
                                        .millisecondsSinceEpoch
                                        .toString(),
                                    description: _descController.text,
                                    amount: double.tryParse(
                                        _amountController.text) ??
                                        0,
                                    type: _selectedType,
                                    category: _selectedCategory,
                                    date: DateTime.now(),
                                  ));
                                });
                                Navigator.pop(context);
                              }
                            },
                            child: Text("Add",
                                style: GoogleFonts.orbitron(
                                    color: Colors.black)),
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
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.tealAccent),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.cyanAccent, width: 2)),
      ),
      validator: (v) => v?.isEmpty ?? true ? "Required" : null,
    );
  }

  Widget _buildDropdown({
    required String value,
    required String label,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: const Color(0xFF1A1A2E),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.tealAccent),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
      ),
      items: items
          .map((t) => DropdownMenuItem(value: t, child: Text(t)))
          .toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _transactions.isEmpty
          ? Center(
          child: Text("No transactions yet",
              style:
              GoogleFonts.exo2(fontSize: 16, color: Colors.white70)))
          : ListView.builder(
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        itemCount: _transactions.length,
        itemBuilder: (ctx, i) {
          final tx = _transactions[i];
          return Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Dismissible(
              key: Key(tx.id),
              direction: DismissDirection.endToStart,
              background: Container(
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child: const Icon(Icons.delete, color: Colors.red),
              ),
              onDismissed: (_) =>
                  setState(() => _transactions.removeAt(i)),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        offset: const Offset(4, 4),
                        blurRadius: 8),
                  ],
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Icon(
                    tx.type == 'Expense'
                        ? Icons.arrow_upward
                        : Icons.arrow_downward,
                    color: tx.type == 'Expense'
                        ? Colors.redAccent
                        : Colors.greenAccent,
                    size: 28,
                  ),
                  title: Text(tx.description,
                      style: GoogleFonts.orbitron(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  subtitle: Text(
                    "${tx.date.toString().substring(0, 10)} • ${tx.type} • ${tx.category}",
                    style: GoogleFonts.exo2(color: Colors.white70),
                  ),
                  trailing: Text(
                    "\$${tx.amount.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: tx.type == 'Expense'
                          ? Colors.redAccent
                          : Colors.greenAccent,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTransaction,
        backgroundColor: Colors.tealAccent,
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }
}