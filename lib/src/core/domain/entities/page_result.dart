// @author:     Sebastian Diaz
// Purpose:     Shared page container for paginated endpoints.
// Comments:    Single source of truth to avoid type mismatches across repos.
// Date:        03.09.2025
// -----------------------------------------------------------------------------------------

class PageResult<T> {
  final List<T> items;
  final int page;       // 1-based
  final int pageSize;
  final int total;

  const PageResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  int get totalPages {
    if (pageSize <= 0) return 1;
    final t = (total / pageSize).ceil();
    return t < 1 ? 1 : t;
  }

  bool get hasNext => page < totalPages;
}
