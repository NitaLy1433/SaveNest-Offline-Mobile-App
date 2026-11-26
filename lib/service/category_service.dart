import '../model/category.dart';
import '../model/transaction.dart';
import '../model/transaction_type.dart';

class CategoryService {
  final List<Category> categories = [];

  CategoryService() {
    _initializeDefaultCategories();
  }

  void _initializeDefaultCategories() {
    
    categories.addAll([
      Category(
        id: 1,
        name: 'Salary',
        isCustom: false,
        type: CategoryType.income,
      ),
      Category(
        id: 2,
        name: 'Freelance',
        isCustom: false,
        type: CategoryType.income,
      ),
      Category(
        id: 3,
        name: 'Business',
        isCustom: false,
        type: CategoryType.income,
      ),
      Category(
        id: 4,
        name: 'Gift',
        isCustom: false,
        type: CategoryType.income,
      ),
      Category(
        id: 5,
        name: 'Other Income',
        isCustom: false,
        type: CategoryType.income,
      ),

      
      Category(
        id: 6,
        name: 'Food',
        isCustom: false,
        type: CategoryType.expense,
      ),
      Category(
        id: 7,
        name: 'Cafe',
        isCustom: false,
        type: CategoryType.expense,
      ),
      Category(
        id: 8,
        name: 'Entertainment',
        isCustom: false,
        type: CategoryType.expense,
      ),
      Category(
        id: 9,
        name: 'Transport',
        isCustom: false,
        type: CategoryType.expense,
      ),
      Category(
        id: 10,
        name: 'Health',
        isCustom: false,
        type: CategoryType.expense,
      ),
      Category(
        id: 11,
        name: 'Pets',
        isCustom: false,
        type: CategoryType.expense,
      ),
      Category(
        id: 12,
        name: 'Family',
        isCustom: false,
        type: CategoryType.expense,
      ),
      Category(
        id: 13,
        name: 'Clothes',
        isCustom: false,
        type: CategoryType.expense,
      ),
    ]);
  }

  
  List<Category> getAllCategories() {
    return List.unmodifiable(categories);
  }

  
  List<Category> getCategoriesByType(CategoryType type) {
    return categories.where((category) => category.type == type).toList();
  }

  
  Category? getCategoryById(int id) {
    try {
      return categories.firstWhere((category) => category.id == id);
    } catch (_) {
      return null;
    }
  }

 
  void addCategory(Category category) {
    if (category.name.trim().isEmpty) {
      throw Exception('Category name cannot be empty.');
    }

    final nameExists = categories.any(
      (c) => c.name.toLowerCase() == category.name.trim().toLowerCase(),
    );

    if (nameExists) {
      throw Exception('Category name already exists.');
    }

    final idExists = categories.any((c) => c.id == category.id);

    if (idExists) {
      throw Exception('Category ID already exists.');
    }

    if (!category.isCustom) {
      throw Exception('Only custom categories can be added.');
    }

    category.name = category.name.trim();
    categories.add(category);
  }

  
  void updateCategory(int id, String newName) {
    final category = getCategoryById(id);

    if (category == null) {
      throw Exception('Category not found.');
    }

    if (!category.isCustom) {
      throw Exception('Default categories cannot be modified.');
    }

    if (newName.trim().isEmpty) {
      throw Exception('Category name cannot be empty.');
    }

    final nameExists = categories.any(
      (c) =>
          c.id != id &&
          c.name.toLowerCase() == newName.trim().toLowerCase(),
    );

    if (nameExists) {
      throw Exception('Category name already exists.');
    }

    category.name = newName.trim();
  }


  void deleteCategory(int id) {
    final category = getCategoryById(id);

    if (category == null) {
      throw Exception('Category not found.');
    }

    if (!category.isCustom) {
      throw Exception('Default categories cannot be deleted.');
    }

    if (category.transactions.isNotEmpty) {
      throw Exception('Cannot delete a category with transactions.');
    }

    categories.remove(category);
  }

 
  double calculateCategorySpending(int categoryId) {
    final category = getCategoryById(categoryId);

    if (category == null) {
      throw Exception('Category not found.');
    }

    if (category.type == CategoryType.income) {
      return 0.0;
    }

    return category.transactions.fold<double>(
      0.0,
      (total, transaction) => total + transaction.amount,
    );
  }
}