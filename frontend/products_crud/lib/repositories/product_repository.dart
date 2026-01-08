import '../services/api_service.dart';

class ProductRepository {
  Future<ApiResponse> fetchProducts({
    required int page,
    required int limit,
    String search = "",
    int? categoryId,
    String sortBy = "name",
  }) {
    return ApiService.get(
      "/products",
      params: {
        "page": page.toString(),
        "limit": limit.toString(),
        "search": search,
        "sort_by": sortBy,
        if (categoryId != null) "category_id": categoryId.toString(),
      },
    );
  }
}
