import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/todo.dart';
import '../models/transaction.dart' as model;

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection References
  CollectionReference get _todosRef => _firestore.collection('todos');
  CollectionReference get _transactionsRef =>
      _firestore.collection('transactions');

  // Todo Operations
  Future<void> addTodo(Todo todo) async {
    await _todosRef.doc(todo.id).set(todo.toMap());
  }

  Stream<List<Todo>> getTodos() {
    return _todosRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Todo.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> updateTodo(Todo todo) async {
    await _todosRef.doc(todo.id).update(todo.toMap());
  }

  Future<void> deleteTodo(String id) async {
    await _todosRef.doc(id).delete();
  }

  // Transaction Operations
  Future<void> addTransaction(model.Transaction transaction) async {
    await _transactionsRef.doc(transaction.id).set(transaction.toMap());
  }

  Stream<List<model.Transaction>> getTransactions() {
    return _transactionsRef
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return model.Transaction.fromFirestore(
            doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> deleteTransaction(String id) async {
    await _transactionsRef.doc(id).delete();
  }
}
