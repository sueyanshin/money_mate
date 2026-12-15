import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:money_mate/core/constants/default_categories.dart';
import 'package:money_mate/core/extensions/firestore_extension.dart';
import 'package:money_mate/models/category_model.dart';

class CategoryService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  new({required this._auth, required this._firestore});

  CollectionReference<Map<String, dynamic>> get _userCategoriesRef {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception("User not authenticated");
    return _firestore.collection("users").doc(uid).collection("categories");
  }

  Stream<List<CategoryModel>> watchCategories() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value([]);

    return _userCategoriesRef.snapshots().map((snapshot) {
      final customCategories = snapshot.docs
          .map((doc) => CategoryModel.fromFirestore(doc))
          .toList();
      return [...DefaultCategories.all, ...customCategories];
    });
  }

  Future<void> addCategory({
    required String title,
    required TransactionType type,
    required int iconCodePoint,
    required int colorValue,
  }) async {
    try {
      final docRef = _userCategoriesRef.doc();
      final category = CategoryModel(
        id: docRef.id,
        name: title.trim(),
        type: type,
        iconCodePoint: iconCodePoint,
        colorValue: colorValue,
        isDefault: false,
      );

      await docRef.set(category.toMap()).withOfflineSupport();
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? "Failed to add category");
    }
  }

  Future<void> updateCategory(CategoryModel category) async {
    if (category.isDefault) {
      throw Exception("Default category cannot be edited");
    }
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw Exception("User not authenticated");

    try {
      final batch = _firestore.batch();

      final categoryRef = _userCategoriesRef.doc(category.id);
      batch.update(categoryRef, category.toMap());

      final txQuery = await _firestore
          .collection("users")
          .doc(uid)
          .collection("transactions")
          .where('categoryId', isEqualTo: category.id)
          .get();

      for (final doc in txQuery.docs) {
        batch.update(doc.reference, {
          'categoryName': category.name,
          'categoryIconCode': category.iconCodePoint,
          'categoryColorValue': category.colorValue,
        });
      }

      await batch.commit().withOfflineSupport();
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? "Failed to update category");
    }
  }

  Future<void> deleteCategory(CategoryModel category) async {
    if (category.isDefault) {
      throw Exception("Default category cannot be deleted");
    }
    try {
      await _userCategoriesRef.doc(category.id).delete().withOfflineSupport();
    } on FirebaseException catch (e) {
      throw Exception(e.message ?? "Failed to delete category");
    }
  }
}
