import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/transaction.dart';
import '../services/firebase_service.dart';

class MoneyManagerScreen extends StatefulWidget {
  const MoneyManagerScreen({super.key});

  @override
  State<MoneyManagerScreen> createState() => _MoneyManagerScreenState();
}

class _MoneyManagerScreenState extends State<MoneyManagerScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  @override
  void initState() {
    super.initState();
  }

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  bool _isExpense = true;

  void _addTransaction() async {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null) return;

    final newTransaction = Transaction(
      id: const Uuid().v4(),
      title: _titleController.text,
      amount: amount,
      date: DateTime.now(),
      isExpense: _isExpense,
    );

    await _firebaseService.addTransaction(newTransaction);

    _titleController.clear();
    _amountController.clear();
    Navigator.pop(context);
  }

  void _deleteTransaction(Transaction transaction) async {
    await _firebaseService.deleteTransaction(transaction.id);
  }

  void _showAddTransactionDialog() {
    _isExpense = true; // Reset to default
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title:
              const Text('> ADD_TRANSACTION', style: TextStyle(fontSize: 22)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Expense'),
                      selected: _isExpense,
                      showCheckmark: false,
                      onSelected: (selected) {
                        setState(() => _isExpense = true);
                      },
                      selectedColor: Colors.red.withValues(alpha: 0.2),
                      side: BorderSide(
                        color: _isExpense ? Colors.red : Colors.grey,
                      ),
                      labelStyle: TextStyle(
                        color: _isExpense ? Colors.red : Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Income'),
                      selected: !_isExpense,
                      showCheckmark: false,
                      onSelected: (selected) {
                        setState(() => _isExpense = false);
                      },
                      selectedColor: Colors.green.withValues(alpha: 0.2),
                      side: BorderSide(
                        color: !_isExpense ? Colors.green : Colors.grey,
                      ),
                      labelStyle: TextStyle(
                        color: !_isExpense ? Colors.green : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: _addTransaction,
              child: const Text('ADD'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '฿');

    return Scaffold(
      appBar: AppBar(
        title: const Text('> MONEY_MANAGER'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: StreamBuilder<List<Transaction>>(
        stream: _firebaseService.getTransactions(),
        builder: (context, snapshot) {
          final transactions = snapshot.data ?? [];

          final totalIncome = transactions
              .where((item) => !item.isExpense)
              .fold(0.0, (sum, item) => sum + item.amount);

          final totalExpense = transactions
              .where((item) => item.isExpense)
              .fold(0.0, (sum, item) => sum + item.amount);

          final totalBalance = totalIncome - totalExpense;

          return Column(
            children: [
              // Balance Card
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'TOTAL BALANCE',
                      style: TextStyle(
                        fontSize: 14,
                        letterSpacing: 1.5,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currencyFormat.format(totalBalance),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: totalBalance >= 0
                            ? Theme.of(context).colorScheme.primary
                            : Colors.red,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'INCOME',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              currencyFormat.format(totalIncome),
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          height: 30,
                          width: 1,
                          color: Colors.grey.withValues(alpha: 0.3),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'EXPENSE',
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              currencyFormat.format(totalExpense),
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '> RECENT_TRANSACTIONS',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: transactions.isEmpty
                    ? const Center(
                        child: Text(
                          '// No transactions found.\n// Tap + to add one.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final tx = transactions[index];
                          return Slidable(
                            key: Key(tx.id),
                            endActionPane: ActionPane(
                              motion: const ScrollMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (context) =>
                                      _deleteTransaction(tx),
                                  backgroundColor: Colors.red,
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete,
                                  label: 'Delete',
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: tx.isExpense
                                    ? Colors.red.withValues(alpha: 0.1)
                                    : Colors.green.withValues(alpha: 0.1),
                                child: Icon(
                                  tx.isExpense
                                      ? Icons.arrow_downward
                                      : Icons.arrow_upward,
                                  color:
                                      tx.isExpense ? Colors.red : Colors.green,
                                ),
                              ),
                              title: Text(tx.title),
                              subtitle: Text(DateFormat('yyyy-MM-dd HH:mm')
                                  .format(tx.date)),
                              trailing: Text(
                                '${tx.isExpense ? '-' : '+'}${currencyFormat.format(tx.amount)}',
                                style: TextStyle(
                                  color:
                                      tx.isExpense ? Colors.red : Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTransactionDialog,
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: const Icon(Icons.add),
      ),
    );
  }
}
