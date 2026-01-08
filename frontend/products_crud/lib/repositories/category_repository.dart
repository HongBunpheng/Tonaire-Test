import '../services/api_service.dart';

class CategoryRepository {
  Future<ApiResponse> getCategories({String search = ""}) {
    return ApiService.get(
      "/categories",
      params: search.isEmpty ? null : {"search": search},
    );
  }

  Future<ApiResponse> createCategory(String name) {
    return ApiService.post("/categories", {"name": name});
  }

  Future<ApiResponse> updateCategory(int id, String name) {
    return ApiService.put("/categories/$id", {"name": name});
  }

  Future<ApiResponse> deleteCategory(int id) {
    return ApiService.delete("/categories/$id");
  }
}
