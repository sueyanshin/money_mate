import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:money_mate/core/constants/default_categories.dart';
import 'package:money_mate/models/category_model.dart';
import 'package:money_mate/models/transaction_model.dart';

class DemoDataService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  DemoDataService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _txRef {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated.');
    return _firestore.collection('users').doc(uid).collection('transactions');
  }

  CategoryModel _cat(String id) {
    return DefaultCategories.all.firstWhere((c) => c.id == id);
  }

  /// Seeds realistic MMK transactions across Nov & Dec 2026 for showcase
  Future<void> seedShowcaseData() async {
    final batch = _firestore.batch();

    final demoItems = <TransactionModel>[
      // ================= DECEMBER 2026 (Current Month) =================
      // Today (Dec 17, 2026)
      _buildTx(
        cat: _cat('food'),
        amount: 6500,
        title: 'Shan Noodle & Tea',
        dateTime: DateTime(2026, 12, 17, 8, 30),
        note: 'Morning breakfast near Mayangone',
      ),
      _buildTx(
        cat: _cat('transport'),
        amount: 4500,
        title: 'Grab Ride to Office',
        dateTime: DateTime(2026, 12, 17, 9, 15),
      ),

      // Yesterday (Dec 16, 2026)
      _buildTx(
        cat: _cat('food'),
        amount: 28500,
        title: 'City Mart Groceries',
        dateTime: DateTime(2026, 12, 16, 18, 40),
        note: 'Weekly fruits, snacks & pantry items',
      ),
      _buildTx(
        cat: _cat('entertainment'),
        amount: 14000,
        title: 'JCGV Cinema Tickets',
        dateTime: DateTime(2026, 12, 16, 15, 20),
        note: 'Weekend movie with friends',
      ),

      // Dec 12, 2026 (Freelance Income)
      _buildTx(
        cat: _cat('freelance'),
        amount: 250000,
        title: 'Flutter UI Freelance Project',
        dateTime: DateTime(2026, 12, 12, 14, 0),
        note: 'Milestone 1 payment via KBZPay',
      ),

      // Dec 10, 2026 (Bills)
      _buildTx(
        cat: _cat('bills'),
        amount: 35000,
        title: 'Myanmar Net Fiber Wi-Fi',
        dateTime: DateTime(2026, 12, 10, 11, 10),
        note: 'Monthly home internet renewal',
      ),
      _buildTx(
        cat: _cat('bills'),
        amount: 10000,
        title: 'ATOM Data Package',
        dateTime: DateTime(2026, 12, 10, 11, 15),
      ),

      // Dec 6, 2026 (Shopping & Health)
      _buildTx(
        cat: _cat('shopping'),
        amount: 65000,
        title: 'Junction Square Clothing',
        dateTime: DateTime(2026, 12, 6, 16, 45),
      ),
      _buildTx(
        cat: _cat('health'),
        amount: 18000,
        title: 'AA Pharmacy Vitamins',
        dateTime: DateTime(2026, 12, 6, 17, 30),
      ),

      // Dec 1, 2026 (Monthly Salary)
      _buildTx(
        cat: _cat('salary'),
        amount: 850000,
        title: 'December Monthly Salary',
        dateTime: DateTime(2026, 12, 1, 10, 0),
        note: 'Main payroll deposit',
      ),

      // ================= NOVEMBER 2026 (For Comparison Badges) =================
      _buildTx(
        cat: _cat('salary'),
        amount: 850000,
        title: 'November Monthly Salary',
        dateTime: DateTime(2026, 11, 1, 10, 0),
      ),
      _buildTx(
        cat: _cat('bonus'),
        amount: 120000,
        title: 'Performance Bonus',
        dateTime: DateTime(2026, 11, 20, 16, 0),
      ),
      _buildTx(
        cat: _cat('food'),
        amount: 95000,
        title: 'Monthly Dining & Hotpot',
        dateTime: DateTime(2026, 11, 18, 19, 30),
      ),
      _buildTx(
        cat: _cat('bills'),
        amount: 48000,
        title: 'Electricity & Fiber Bill',
        dateTime: DateTime(2026, 11, 12, 10, 20),
      ),
      _buildTx(
        cat: _cat('transport'),
        amount: 55000,
        title: 'YBS & Grab Commute',
        dateTime: DateTime(2026, 11, 15, 18, 10),
      ),
      _buildTx(
        cat: _cat('shopping'),
        amount: 82000,
        title: 'Online Gadget Accessories',
        dateTime: DateTime(2026, 11, 24, 14, 50),
      ),
    ];

    for (final tx in demoItems) {
      final docRef = _txRef.doc();
      batch.set(docRef, tx.copyWith(id: docRef.id).toMap());
    }

    await batch.commit();
  }

  /// Deletes all transactions so you can reset before/after a live demo
  Future<void> clearAllTransactions() async {
    final snapshot = await _txRef.get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  TransactionModel _buildTx({
    required CategoryModel cat,
    required double amount,
    required String title,
    required DateTime dateTime,
    String? note,
  }) {
    return TransactionModel(
      id: '',
      type: cat.type,
      amount: amount,
      categoryId: cat.id,
      categoryName: cat.name,
      categoryIconCode: cat.iconCodePoint,
      categoryColorValue: cat.colorValue,
      title: title,
      dateTime: dateTime,
      note: note,
    );
  }
}
