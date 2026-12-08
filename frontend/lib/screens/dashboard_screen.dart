// lib/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../widgets/kpi_card.dart';
import '../widgets/section_header.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedLibrarianStudent = "S101";
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prov = Provider.of<LibraryProvider>(context, listen: false);
      if (prov.overview == null) {
        prov.loadOverview();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<LibraryProvider>(context);

    if (prov.isLoadingOverview) {
      return const Center(child: CircularProgressIndicator());
    }

    if (prov.overviewError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: AppTheme.error, size: 48),
            const SizedBox(height: 16),
            Text(
              "Connection Error",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Text(
                prov.overviewError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF94A3B8)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => prov.loadOverview(),
              icon: const Icon(Icons.refresh),
              label: const Text("Retry Connection"),
            ),
          ],
        ),
      );
    }

    final ov = prov.overview;
    if (ov == null) {
      return const Center(child: Text("No library data available"));
    }

    final counts = ov.counts;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // High-End Editorial Hero Banner
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F1D36), Color(0xFF161838), Color(0xFF0B1325)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.primary.withOpacity(0.22)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.06),
                  blurRadius: 28,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.secondary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.secondary.withOpacity(0.4)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.circle, size: 7, color: AppTheme.secondary),
                                SizedBox(width: 6),
                                Text("LIVE SYSTEM", style: TextStyle(color: AppTheme.secondary, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            "UE25CS2301 · PBL",
                            style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.6),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "Intelligent Library Management System",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Mathematical Modelling, Discrete Structures & AI-Based Budget Optimization",
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _buildPill("SymPy Logic"),
                          _buildPill("Combinatorics"),
                          _buildPill("Hasse Poset"),
                          _buildPill("Recurrences"),
                          _buildPill("NetworkX"),
                          _buildPill("Lagrange AI"),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => prov.loadOverview(),
                  icon: const Icon(Icons.refresh_rounded, color: AppTheme.primary),
                  tooltip: "Refresh Overview",
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // KPI Cards Grid
          SectionHeader(
            title: "Live Library Metrics",
            subtitle: "Real-time automated inventory and transaction statistics",
            trailing: Chip(
              label: Text("BaseURL: ${prov.apiService.baseUrl}", style: const TextStyle(fontSize: 11)),
              backgroundColor: const Color(0xFF1E293B),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 700;
              return GridView.count(
                crossAxisCount: isWide ? 4 : 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: isWide ? 2.2 : 1.6,
                children: [
                  KpiCard(
                    title: "Total Students",
                    value: "${counts['total_students'] ?? 0}",
                    icon: Icons.school,
                    accentColor: AppTheme.primary,
                    subtitle: "Registered Patrons",
                  ),
                  KpiCard(
                    title: "Total Books",
                    value: "${counts['total_books'] ?? 0}",
                    icon: Icons.menu_book,
                    accentColor: AppTheme.secondary,
                    subtitle: "Catalog Volumes",
                  ),
                  KpiCard(
                    title: "Active Issues",
                    value: "${counts['active_issues'] ?? 0}",
                    icon: Icons.assignment_turned_in,
                    accentColor: AppTheme.tertiary,
                    subtitle: "Circulating Copies",
                  ),
                  KpiCard(
                    title: "Active Reserves",
                    value: "${counts['active_reserves'] ?? 0}",
                    icon: Icons.pending_actions,
                    accentColor: AppTheme.warning,
                    subtitle: "Pending Queues",
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // My Borrowed Books & Content Reader Section
          SectionHeader(
            title: prov.isLibrarian ? "Currently Issued Books & Content" : "My Borrowed Books & Content",
            subtitle: prov.isLibrarian
                ? "Active books held by students with full study material"
                : "Books you have taken — read full chapter content below",
          ),
          if (ov.borrowedBooks.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    Icon(Icons.menu_book_outlined, color: AppTheme.primary.withOpacity(0.7), size: 28),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        prov.isLibrarian
                            ? "No books are currently issued. Use the catalog below to issue a book to a student."
                            : "You haven't borrowed any books yet. Select a book from the catalog below to unlock and read its content!",
                        style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: ov.borrowedBooks.map((bb) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.secondary.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppTheme.secondary.withOpacity(0.4)),
                              ),
                              child: const Icon(Icons.auto_stories, color: AppTheme.secondary, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${bb.bookId}: ${bb.title}",
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    "By ${bb.author} · ${bb.categoryName}${prov.isLibrarian ? ' · Held by ${bb.studentName} (${bb.studentId})' : ''}",
                                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: prov.isProcessingBookAction
                                  ? null
                                  : () async {
                                      try {
                                        final res = await prov.returnBook(
                                          bookId: bb.bookId,
                                          studentId: prov.isLibrarian ? bb.studentId : null,
                                        );
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(res['message'] ?? 'Returned'), backgroundColor: AppTheme.primary),
                                        );
                                      } catch (e) {
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
                                        );
                                      }
                                    },
                              icon: const Icon(Icons.assignment_return_outlined, size: 16),
                              label: const Text("Return", style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF090E1A),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.white.withOpacity(0.07)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "BOOK CONTENT & STUDY NOTES",
                                style: TextStyle(color: AppTheme.primary, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                bb.content,
                                style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 13, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 24),

          // Books Catalog Table
          SectionHeader(
            title: "Books Catalog & Selection",
            subtitle: prov.isLibrarian
                ? "Select a student and issue, reserve, or return books"
                : "Search and select any book below to borrow or reserve using Unit 1 Logic",
            trailing: prov.isLibrarian && ov.students.isNotEmpty
                ? SizedBox(
                    width: 220,
                    child: DropdownButtonFormField<String>(
                      value: ov.students.any((s) => s.studentId == _selectedLibrarianStudent)
                          ? _selectedLibrarianStudent
                          : ov.students.first.studentId,
                      decoration: const InputDecoration(labelText: "Target Student", isDense: true),
                      items: ov.students
                          .map((s) => DropdownMenuItem(value: s.studentId, child: Text("${s.studentId}: ${s.name}")))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedLibrarianStudent = val);
                      },
                    ),
                  )
                : null,
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: "Search books by title, author, or category...",
                prefixIcon: Icon(Icons.search, size: 20, color: Color(0xFF64748B)),
                isDense: true,
              ),
            ),
          ),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFF090E1A)),
                columns: const [
                  DataColumn(label: Text("Book ID", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Title", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Author", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Category", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Stock Level", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Demand", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Action", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: ov.books.where((b) {
                  if (_searchQuery.isEmpty) return true;
                  return b.title.toLowerCase().contains(_searchQuery) ||
                      b.author.toLowerCase().contains(_searchQuery) ||
                      b.categoryName.toLowerCase().contains(_searchQuery) ||
                      b.bookId.toLowerCase().contains(_searchQuery);
                }).map((b) {
                  final isOut = b.copiesAvailable == 0;
                  final targetSid = prov.isLibrarian ? _selectedLibrarianStudent : prov.currentUser?.studentId;
                  final issuesCount = ov.transactions
                      .where((t) => t.studentId == targetSid && t.bookId == b.bookId && t.action == 'issue')
                      .length;
                  final returnsCount = ov.transactions
                      .where((t) => t.studentId == targetSid && t.bookId == b.bookId && t.action == 'return')
                      .length;
                  final hasBorrowed = issuesCount > returnsCount;

                  return DataRow(cells: [
                    DataCell(Text(b.bookId, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.primary))),
                    DataCell(Text(b.title)),
                    DataCell(Text(b.author)),
                    DataCell(Text(b.categoryName)),
                    DataCell(
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOut ? "0 / ${b.copiesTotal} (Out)" : "${b.copiesAvailable} / ${b.copiesTotal} In Stock",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isOut ? AppTheme.error : AppTheme.secondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 100,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: b.copiesTotal > 0 ? b.copiesAvailable / b.copiesTotal : 0,
                                minHeight: 5,
                                backgroundColor: Colors.white.withOpacity(0.08),
                                valueColor: AlwaysStoppedAnimation<Color>(isOut ? AppTheme.error : AppTheme.secondary),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(Text("${b.demandScore} / 10")),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isOut ? AppTheme.warning : AppTheme.primary,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onPressed: prov.isProcessingBookAction
                                ? null
                                : () async {
                                    try {
                                      final res = await prov.selectBook(
                                        bookId: b.bookId,
                                        studentId: prov.isLibrarian ? _selectedLibrarianStudent : null,
                                      );
                                      if (!mounted) return;
                                      final status = res['status'] ?? '';
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(res['message'] ?? 'Updated'),
                                          backgroundColor: status == 'issued'
                                              ? AppTheme.secondary
                                              : (status == 'reserved' ? AppTheme.warning : AppTheme.error),
                                        ),
                                      );
                                    } catch (e) {
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
                                      );
                                    }
                                  },
                            child: Text(isOut ? "Reserve" : "Select / Borrow", style: const TextStyle(fontSize: 12)),
                          ),
                          if (hasBorrowed) ...[
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: prov.isProcessingBookAction
                                  ? null
                                  : () async {
                                      try {
                                        final res = await prov.returnBook(
                                          bookId: b.bookId,
                                          studentId: prov.isLibrarian ? _selectedLibrarianStudent : null,
                                        );
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(res['message'] ?? 'Returned'), backgroundColor: AppTheme.primary),
                                        );
                                      } catch (e) {
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
                                        );
                                      }
                                    },
                              child: const Text("Return", style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Real Transactions Log
          const SectionHeader(
            title: "Live Transactions Log",
            subtitle: "Real-time issue, reservation, and return records",
          ),
          Card(
            child: ov.transactions.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Center(
                      child: Text(
                        "No transactions yet. Select a book above to issue or reserve!",
                        style: TextStyle(color: Color(0xFF94A3B8)),
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(const Color(0xFF0F172A)),
                      columns: const [
                        DataColumn(label: Text("Txn #", style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text("Student", style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text("Book", style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text("Action", style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text("Timestamp", style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: ov.transactions.map((t) {
                        final color = t.action == 'issue'
                            ? AppTheme.secondary
                            : (t.action == 'reserve' ? AppTheme.warning : AppTheme.primary);
                        return DataRow(cells: [
                          DataCell(Text("#${t.txnId}")),
                          DataCell(Text("${t.studentId} (${t.studentName})")),
                          DataCell(Text("${t.bookId}: ${t.bookTitle}")),
                          DataCell(Text(t.action.toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.bold))),
                          DataCell(Text(t.timestamp, style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)))),
                        ]);
                      }).toList(),
                    ),
                  ),
          ),
          const SizedBox(height: 24),

          // Students Table
          const SectionHeader(
            title: "Registered Students & Library Cards",
            subtitle: "Academic semester, borrow status, and active fine records",
          ),
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(const Color(0xFF0F172A)),
                columns: const [
                  DataColumn(label: Text("Student ID", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Name", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Semester", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Card ID", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Borrowed", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Status", style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text("Fines", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: ov.students.map((s) {
                  final heldTitles = ov.borrowedBooks
                      .where((bb) => bb.studentId == s.studentId)
                      .map((bb) => "${bb.bookId}: ${bb.title}")
                      .toList();
                  final borrowedLabel = heldTitles.isEmpty
                      ? "0 books"
                      : "${s.booksBorrowed} (${heldTitles.join(', ')})";
                  return DataRow(cells: [
                    DataCell(Text(s.studentId, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.primary))),
                    DataCell(Text(s.name)),
                    DataCell(Text("Semester ${s.semester}")),
                    DataCell(Text(s.cardId, style: const TextStyle(fontFamily: 'monospace'))),
                    DataCell(Text(borrowedLabel)),
                    DataCell(
                      Text(
                        s.isActive ? "Active" : "Inactive",
                        style: TextStyle(
                          color: s.isActive ? AppTheme.secondary : AppTheme.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        s.hasOverdue ? "₹${s.fineAmount} (Overdue)" : "₹0.00",
                        style: TextStyle(
                          color: s.hasOverdue ? AppTheme.error : const Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPill(String text) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
