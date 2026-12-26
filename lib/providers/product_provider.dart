import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider extends ChangeNotifier {
  final api = ApiService();
  List<Product> products = [];
  Product? selected;
  bool loading = false;
  bool failed = false;
  bool disposed = false;

  Future<void> load({int? id}) async {
    loading = true;
    failed = false;
    notifyListeners();
    try {
      if (id == null) {
        products = await api.products();
      } else {
        selected = await api.details(id);
      }
    } catch (_) {
      failed = true;
    }
    loading = false;
    if (!disposed) notifyListeners();
  }

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}
