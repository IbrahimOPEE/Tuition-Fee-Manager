import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/tuition_provider.dart';
import '../models/student.dart';
import '../models/batch.dart';
import 'fee_details_screen.dart';
import 'fee_history_screen.dart';

class FeesScreen extends StatefulWidget {
  const FeesScreen({super.key});

  @override
  State<FeesScreen> createState() => _FeesScreenState();
}

class _FeesScreenState extends State<FeesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'All';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        title: const Text(
          'Fee Management',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FeeHistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.black,
          indicatorWeight: 3,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Paid'),
            Tab(text: 'Overview'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildPendingTab(),
                _buildPaidTab(),
                _buildOverviewTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: TextField(
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search students...',
          prefixIcon: const Icon(Icons.search, color: Colors.black),
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildPendingTab() {
    return Consumer<TuitionProvider>(
      builder: (context, provider, child) {
        final now = DateTime.now();
        final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
        
        var pendingStudents = provider.students
            .where((student) => !student.paidMonths.contains(currentMonth))
            .toList();

        if (_searchQuery.isNotEmpty) {
          pendingStudents = pendingStudents
              .where((s) => s.name.toLowerCase().contains(_searchQuery.toLowerCase()))
              .toList();
        }

        if (_selectedFilter != 'All') {
          pendingStudents = pendingStudents
              .where((s) => provider.batches
                  .firstWhere((b) => b.id == s.batchId)
                  .className == _selectedFilter)
              .toList();
        }

        if (pendingStudents.isEmpty) {
          return _buildEmptyState('No pending fees', Icons.check_circle_outline);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pendingStudents.length,
          itemBuilder: (context, index) {
            final student = pendingStudents[index];
            final batch = provider.batches.firstWhere((b) => b.id == student.batchId);
            return _buildFeeCard(student, batch, isPending: true);
          },
        );
      },
    );
  }

  Widget _buildPaidTab() {
    return Consumer<TuitionProvider>(
      builder: (context, provider, child) {
        final now = DateTime.now();
        final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
        
        var paidStudents = provider.students
            .where((student) => student.paidMonths.contains(currentMonth))
            .toList();

        if (_searchQuery.isNotEmpty) {
          paidStudents = paidStudents
              .where((s) => s.name.toLowerCase().contains(_searchQuery.toLowerCase()))
              .toList();
        }

        if (_selectedFilter != 'All') {
          paidStudents = paidStudents
              .where((s) => provider.batches
                  .firstWhere((b) => b.id == s.batchId)
                  .className == _selectedFilter)
              .toList();
        }

        if (paidStudents.isEmpty) {
          return _buildEmptyState('No fees paid yet', Icons.payment);
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: paidStudents.length,
          itemBuilder: (context, index) {
            final student = paidStudents[index];
            final batch = provider.batches.firstWhere((b) => b.id == student.batchId);
            return _buildFeeCard(student, batch, isPending: false);
          },
        );
      },
    );
  }

  Widget _buildOverviewTab() {
    return Consumer<TuitionProvider>(
      builder: (context, provider, child) {
        final now = DateTime.now();
        final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
        
        final totalStudents = provider.students.length;
        final paidCount = provider.students
            .where((s) => s.paidMonths.contains(currentMonth))
            .length;
        final pendingCount = totalStudents - paidCount;
        
        final totalExpected = provider.students
            .fold(0.0, (sum, s) => sum + s.monthlyFee);
        final totalCollected = provider.feesCollectedThisMonth;
        final totalPending = provider.pendingFees;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildOverviewCard(
                'Total Expected',
                '₹${totalExpected.toStringAsFixed(0)}',
                Icons.account_balance_wallet,
                Colors.black,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildOverviewCard(
                      'Collected',
                      '₹${totalCollected.toStringAsFixed(0)}',
                      Icons.check_circle,
                      const Color(0xFF4CAF50),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildOverviewCard(
                      'Pending',
                      '₹${totalPending.toStringAsFixed(0)}',
                      Icons.pending,
                      const Color(0xFFFF9800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildOverviewCard(
                      'Paid Students',
                      paidCount.toString(),
                      Icons.people,
                      const Color(0xFF2196F3),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildOverviewCard(
                      'Pending Students',
                      pendingCount.toString(),
                      Icons.people_outline,
                      const Color(0xFFE91E63),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Collection Rate',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              _buildCollectionProgress(totalCollected, totalExpected),
              const SizedBox(height: 24),
              Text(
                'Batch-wise Summary',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              ...provider.batches.map((batch) {
                final batchStudents = provider.getStudentsByBatch(batch.id);
                final batchPaid = batchStudents
                    .where((s) => s.paidMonths.contains(currentMonth))
                    .length;
                final batchTotal = batchStudents.length;
                final batchCollected = batchStudents
                    .where((s) => s.paidMonths.contains(currentMonth))
                    .fold(0.0, (sum, s) => sum + s.monthlyFee);
                
                return _buildBatchSummaryCard(
                  batch,
                  batchPaid,
                  batchTotal,
                  batchCollected,
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeeCard(Student student, Batch batch, {required bool isPending}) {
    final now = DateTime.now();
    final dueDate = student.getNextDueDate();
    final isOverdue = isPending && dueDate.isBefore(now);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isOverdue ? Colors.red.shade200 : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FeeDetailsScreen(student: student),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: isPending
                      ? (isOverdue ? Colors.red.shade50 : Colors.orange.shade50)
                      : Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isPending ? Icons.pending_actions : Icons.check_circle,
                  color: isPending
                      ? (isOverdue ? Colors.red : Colors.orange)
                      : Colors.green,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      batch.name,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (isPending && isOverdue)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Overdue since ${DateFormat('MMM d').format(dueDate)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${student.monthlyFee.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isPending
                          ? (isOverdue ? Colors.red : Colors.orange)
                          : Colors.green,
                    ),
                  ),
                  if (isPending)
                    TextButton(
                      onPressed: () => _markAsPaid(student),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text('Mark Paid'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            color.withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 32),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionProgress(double collected, double total) {
    final percentage = total > 0 ? (collected / total * 100) : 0;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                '₹${collected.toStringAsFixed(0)} / ₹${total.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.black),
              minHeight: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBatchSummaryCard(Batch batch, int paid, int total, double collected) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF8c52ff).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.class_,
                color: Color(0xFF8c52ff),
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    batch.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$paid/$total students paid',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '₹${collected.toStringAsFixed(0)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _markAsPaid(Student student) async {
    final provider = Provider.of<TuitionProvider>(context, listen: false);
    await provider.markFeePaid(student, DateTime.now());
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fee marked as paid for ${student.name}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _showFilterDialog() {
    final provider = Provider.of<TuitionProvider>(context, listen: false);
    final classes = ['All', ...provider.batches.map((b) => b.className).toSet()];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Class'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: classes.map((className) {
            return RadioListTile<String>(
              title: Text(className),
              value: className,
              groupValue: _selectedFilter,
              onChanged: (value) {
                setState(() {
                  _selectedFilter = value!;
                });
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
