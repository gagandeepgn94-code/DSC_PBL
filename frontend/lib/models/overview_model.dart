// lib/models/overview_model.dart

class LibraryOverview {
  final Map<String, int> counts;
  final List<StudentItem> students;
  final List<BookItem> books;
  final List<CategoryItem> categories;
  final List<TransactionItem> transactions;
  final List<BorrowedBookItem> borrowedBooks;

  LibraryOverview({
    required this.counts,
    required this.students,
    required this.books,
    required this.categories,
    required this.transactions,
    required this.borrowedBooks,
  });

  factory LibraryOverview.fromJson(Map<String, dynamic> json) {
    return LibraryOverview(
      counts: Map<String, int>.from(json['counts'] ?? {}),
      students: (json['students'] as List? ?? [])
          .map((e) => StudentItem.fromJson(e))
          .toList(),
      books: (json['books'] as List? ?? [])
          .map((e) => BookItem.fromJson(e))
          .toList(),
      categories: (json['categories'] as List? ?? [])
          .map((e) => CategoryItem.fromJson(e))
          .toList(),
      transactions: (json['transactions'] as List? ?? [])
          .map((e) => TransactionItem.fromJson(e))
          .toList(),
      borrowedBooks: (json['borrowed_books'] as List? ?? [])
          .map((e) => BorrowedBookItem.fromJson(e))
          .toList(),
    );
  }
}

class StudentItem {
  final String studentId;
  final String name;
  final int semester;
  final int booksBorrowed;
  final bool hasOverdue;
  final double fineAmount;
  final bool isActive;
  final String cardId;

  StudentItem({
    required this.studentId,
    required this.name,
    required this.semester,
    required this.booksBorrowed,
    required this.hasOverdue,
    required this.fineAmount,
    required this.isActive,
    required this.cardId,
  });

  factory StudentItem.fromJson(Map<String, dynamic> json) {
    return StudentItem(
      studentId: json['student_id'] ?? '',
      name: json['name'] ?? '',
      semester: json['semester'] ?? 1,
      booksBorrowed: json['books_borrowed'] ?? 0,
      hasOverdue: (json['has_overdue'] ?? 0) == 1,
      fineAmount: (json['fine_amount'] as num? ?? 0.0).toDouble(),
      isActive: (json['is_active'] ?? 1) == 1,
      cardId: json['card_id'] ?? '',
    );
  }
}

class BookItem {
  final String bookId;
  final String title;
  final String author;
  final int categoryId;
  final String categoryName;
  final int copiesTotal;
  final int copiesAvailable;
  final double demandScore;

  BookItem({
    required this.bookId,
    required this.title,
    required this.author,
    required this.categoryId,
    required this.categoryName,
    required this.copiesTotal,
    required this.copiesAvailable,
    required this.demandScore,
  });

  factory BookItem.fromJson(Map<String, dynamic> json) {
    return BookItem(
      bookId: json['book_id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      categoryId: json['category_id'] ?? 0,
      categoryName: json['category_name'] ?? 'General',
      copiesTotal: json['copies_total'] ?? 0,
      copiesAvailable: json['copies_available'] ?? 0,
      demandScore: (json['demand_score'] as num? ?? 0.0).toDouble(),
    );
  }
}

class CategoryItem {
  final int categoryId;
  final String name;
  final int? parentId;

  CategoryItem({
    required this.categoryId,
    required this.name,
    this.parentId,
  });

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      categoryId: json['category_id'] ?? 0,
      name: json['name'] ?? '',
      parentId: json['parent_id'],
    );
  }
}

class TransactionItem {
  final int txnId;
  final String studentId;
  final String bookId;
  final String studentName;
  final String bookTitle;
  final String action;
  final String timestamp;

  TransactionItem({
    required this.txnId,
    required this.studentId,
    required this.bookId,
    required this.studentName,
    required this.bookTitle,
    required this.action,
    required this.timestamp,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      txnId: json['txn_id'] ?? 0,
      studentId: json['student_id'] ?? '',
      bookId: json['book_id'] ?? '',
      studentName: json['student_name'] ?? '',
      bookTitle: json['book_title'] ?? '',
      action: json['action'] ?? '',
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class BorrowedBookItem {
  final String studentId;
  final String studentName;
  final String bookId;
  final String title;
  final String author;
  final String categoryName;
  final String content;
  final int copiesHeld;

  BorrowedBookItem({
    required this.studentId,
    required this.studentName,
    required this.bookId,
    required this.title,
    required this.author,
    required this.categoryName,
    required this.content,
    required this.copiesHeld,
  });

  factory BorrowedBookItem.fromJson(Map<String, dynamic> json) {
    return BorrowedBookItem(
      studentId: json['student_id'] ?? '',
      studentName: json['student_name'] ?? '',
      bookId: json['book_id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      categoryName: json['category_name'] ?? '',
      content: json['content'] ?? '',
      copiesHeld: json['copies_held'] ?? 1,
    );
  }
}
