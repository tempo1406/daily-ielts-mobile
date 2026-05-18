class SearchData {
  /// Universal search function that can be used for any data type
  /// [items] - List of items to search through
  /// [searchQuery] - The search term
  /// [searchableFields] - List of functions that extract searchable strings from each item
  static List<T> search<T>({
    required List<T> items,
    required String searchQuery,
    required List<String Function(T)> searchableFields,
  }) {
    if (searchQuery.trim().isEmpty) {
      return items;
    }

    final query = searchQuery.toLowerCase().trim();

    return items.where((item) {
      return searchableFields.any((getField) {
        try {
          final fieldValue = getField(item);
          return fieldValue.toLowerCase().contains(query);
        } catch (e) {
          // Handle null or error cases gracefully
          return false;
        }
      });
    }).toList();
  }

  /// Advanced search with multiple query support (space-separated)
  static List<T> advancedSearch<T>({
    required List<T> items,
    required String searchQuery,
    required List<String Function(T)> searchableFields,
    bool matchAllTerms = false, // true = AND logic, false = OR logic
  }) {
    if (searchQuery.trim().isEmpty) {
      return items;
    }

    final queries =
        searchQuery
            .toLowerCase()
            .trim()
            .split(' ')
            .where((q) => q.isNotEmpty)
            .toList();

    return items.where((item) {
      final searchableText = searchableFields
          .map((getField) {
            try {
              return getField(item).toLowerCase();
            } catch (e) {
              return '';
            }
          })
          .join(' ');

      if (matchAllTerms) {
        // AND logic - all terms must be found
        return queries.every((query) => searchableText.contains(query));
      } else {
        // OR logic - at least one term must be found
        return queries.any((query) => searchableText.contains(query));
      }
    }).toList();
  }
}
