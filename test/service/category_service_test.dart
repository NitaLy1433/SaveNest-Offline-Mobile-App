import 'package:flutter_test/flutter_test.dart';

import 'package:savenest/model/category.dart';
import 'package:savenest/model/transaction.dart';
import 'package:savenest/model/transaction_type.dart';
import 'package:savenest/service/category_service.dart';

void main() {
  group('CategoryService', () {
    test('should initialize default categories', () {
      final categoryService = CategoryService();

      expect(categoryService.getAllCategories().length, 13);
    });

    test('should get income categories', () {
      final categoryService = CategoryService();
      final categories = categoryService.getCategoriesByType(
        CategoryType.income,
      );

      expect(categories.length, 5);
    });

    test('should get expense categories', () {
      final categoryService = CategoryService();
      final categories = categoryService.getCategoriesByType(
        CategoryType.expense,
      );

      expect(categories.length, 8);
    });

    test('should add custom category', () {
      final categoryService = CategoryService();
      final category = Category(
        id: 14,
        name: 'Travel',
        isCustom: true,
        type: CategoryType.expense,
      );

      categoryService.addCategory(category);

      expect(categoryService.getCategoryById(14), isNotNull);
    });

    test('should reject empty category name', () {
      final categoryService = CategoryService();
      final category = Category(
        id: 14,
        name: '   ',
        isCustom: true,
        type: CategoryType.expense,
      );

      expect(() => categoryService.addCategory(category), throwsException);
    });

    test('should reject duplicated category name', () {
      final categoryService = CategoryService();
      final category = Category(
        id: 14,
        name: 'Food',
        isCustom: true,
        type: CategoryType.expense,
      );

      expect(() => categoryService.addCategory(category), throwsException);
    });

    test('should reject duplicated category ID', () {
      final categoryService = CategoryService();
      final category = Category(
        id: 6,
        name: 'Travel',
        isCustom: true,
        type: CategoryType.expense,
      );

      expect(() => categoryService.addCategory(category), throwsException);
    });

    test('should update custom category name', () {
      final categoryService = CategoryService();
      categoryService.addCategory(
        Category(
          id: 14,
          name: 'Travel',
          isCustom: true,
          type: CategoryType.expense,
        ),
      );

      categoryService.updateCategory(14, 'Trip');

      expect(categoryService.getCategoryById(14)?.name, 'Trip');
    });

    test('should reject updating default category', () {
      final categoryService = CategoryService();
      expect(
        () => categoryService.updateCategory(6, 'New Food'),
        throwsException,
      );
    });

    test('should delete custom category', () {
      final categoryService = CategoryService();
      categoryService.addCategory(
        Category(
          id: 14,
          name: 'Travel',
          isCustom: true,
          type: CategoryType.expense,
        ),
      );

      categoryService.deleteCategory(14);

      expect(categoryService.getCategoryById(14), isNull);
    });

    test('should reject deleting default category', () {
      final categoryService = CategoryService();
      expect(() => categoryService.deleteCategory(6), throwsException);
    });

    test('uses the expense categories required by the report', () {
      final categoryService = CategoryService();
      expect(
        categoryService
            .getCategoriesByType(CategoryType.expense)
            .map((category) => category.name)
            .toList(),
        [
          'Food',
          'Cafe',
          'Entertainment',
          'Transport',
          'Health',
          'Pets',
          'Family',
          'Clothes',
        ],
      );
    });

    test(
      'calculates category spending and returns zero for empty categories',
      () {
        final categoryService = CategoryService();
        final food = categoryService.getCategoryById(6)!;
        food.addTransaction(
          Transaction(
            id: 1,
            title: 'Lunch',
            amount: 20,
            date: DateTime(2026, 11, 1),
            type: TransactionType.expense,
            categoryId: 6,
          ),
        );
        food.addTransaction(
          Transaction(
            id: 2,
            title: 'Dinner',
            amount: 30,
            date: DateTime(2026, 11, 2),
            type: TransactionType.expense,
            categoryId: 6,
          ),
        );

        expect(categoryService.calculateCategorySpending(6), 50);
        expect(categoryService.calculateCategorySpending(7), 0);
      },
    );

    test('cannot delete a custom category while it has transactions', () {
      final categoryService = CategoryService();
      final category = Category(
        id: 14,
        name: 'Travel',
        isCustom: true,
        type: CategoryType.expense,
      );
      categoryService.addCategory(category);
      category.addTransaction(
        Transaction(
          id: 1,
          title: 'Train',
          amount: 15,
          date: DateTime(2026, 11, 1),
          type: TransactionType.expense,
          categoryId: 14,
        ),
      );

      expect(() => categoryService.deleteCategory(14), throwsException);
    });
  });
}
