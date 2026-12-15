import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:money_mate/core/extensions/firestore_extension.dart';
import 'package:money_mate/models/transaction_model.dart';

class TransactionService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  new({required this._firestore, required this._auth});

  CollectionReference<Map<String, dynamic>> get _userTransactionRef {
    final uid = _auth.currentUser?.uid;

    if (uid == null) throw Exception("User not authenticated");

    return _firestore.collection("users").doc(uid).collection("transactions");
  }

  Stream<List<TransactionModel>> watchTransactions() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _firestore
        .collection("users")
        .doc(uid)
        .collection("transactions")
        .orderBy("dateTime", descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TransactionModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<void> addTransactions(TransactionModel transaction) async {
    try {
      await _userTransactionRef.add(transaction.toMap()).withOfflineSupport();
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? "Failed to add transaction");
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    try {
      await _userTransactionRef
          .doc(transaction.id)
          .update(transaction.toMap())
          .withOfflineSupport();
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? "Failed to update transaction");
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      await _userTransactionRef.doc(id).delete().withOfflineSupport();
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? "Failed to delete transaction");
    }
  }
}
