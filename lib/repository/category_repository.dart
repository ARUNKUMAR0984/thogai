import 'package:hive/hive.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final Box<CategoryModel> _categoryBox =
      Hive.box<CategoryModel>('categories');

  List<CategoryModel> getCategories() {
    return _categoryBox.values.toList();
  }

  Future<void> addCategory(CategoryModel category) async {
    await _categoryBox.put(category.id, category);
  }

  Future<void> deleteCategory(String id) async {
    await _categoryBox.delete(id);
  }
  
}
