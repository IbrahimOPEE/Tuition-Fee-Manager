import 'package:hive/hive.dart';

part 'student.g.dart';

@HiveType(typeId: 1)
class Student extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String batchId;

  @HiveField(2)
  String name;

  @HiveField(3)
  String parentPhone;

  @HiveField(4)
  double monthlyFee;

  @HiveField(5)
  List<String> paidMonths; // Format: "YYYY-MM"

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  int feeDueDay; // Day of month when fee is due (1-31)

  Student({
    required this.id,
    required this.batchId,
    required this.name,
    required this.parentPhone,
    required this.monthlyFee,
    required this.paidMonths,
    required this.createdAt,
    this.feeDueDay = 5, // Default to 5th of every month
  });

  bool isPaidForMonth(DateTime month) {
    String monthKey = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    return paidMonths.contains(monthKey);
  }

  String? getLastPaidMonth() {
    if (paidMonths.isEmpty) return null;
    paidMonths.sort();
    return paidMonths.last;
  }

  DateTime getNextDueDate() {
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    
    if (paidMonths.contains(currentMonth)) {
      // Already paid this month, return next month's due date
      final nextMonth = DateTime(now.year, now.month + 1, feeDueDay);
      return nextMonth;
    } else {
      // Not paid this month, return this month's due date
      return DateTime(now.year, now.month, feeDueDay);
    }
  }
}
