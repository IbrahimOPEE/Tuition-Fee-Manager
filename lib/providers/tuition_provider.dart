import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/batch.dart';
import '../models/student.dart';
import '../services/database_service.dart';

class TuitionProvider extends ChangeNotifier {
  List<Batch> _batches = [];
  List<Student> _students = [];

  List<Batch> get batches => _batches;
  List<Student> get students => _students;

  TuitionProvider() {
    loadData();
  }

  void loadData() {
    _batches = DatabaseService.getAllBatches();
    _students = DatabaseService.getAllStudents();
    notifyListeners();
  }

  // Dashboard statistics
  int get totalBatches => _batches.length;
  int get totalStudents => _students.length;

  double get feesCollectedThisMonth {
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    
    return _students
        .where((student) => student.paidMonths.contains(currentMonth))
        .fold(0.0, (sum, student) => sum + student.monthlyFee);
  }

  double get pendingFees {
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    
    return _students
        .where((student) => !student.paidMonths.contains(currentMonth))
        .fold(0.0, (sum, student) => sum + student.monthlyFee);
  }

  // Batch operations
  Future<void> addBatch(Batch batch) async {
    await DatabaseService.addBatch(batch);
    loadData();
  }

  Future<void> updateBatch(Batch batch) async {
    await batch.save();
    loadData();
  }

  Future<void> deleteBatch(String batchId) async {
    await DatabaseService.deleteBatch(batchId);
    loadData();
  }

  List<Student> getStudentsByBatch(String batchId) {
    return _students.where((s) => s.batchId == batchId).toList();
  }

  int getStudentCountForBatch(String batchId) {
    return getStudentsByBatch(batchId).length;
  }

  // Student operations
  Future<void> addStudent(Student student) async {
    await DatabaseService.addStudent(student);
    loadData();
  }

  Future<void> updateStudent(Student student) async {
    await student.save();
    loadData();
  }

  Future<void> deleteStudent(String studentId) async {
    await DatabaseService.deleteStudent(studentId);
    loadData();
  }

  Future<void> markFeePaid(Student student, DateTime month) async {
    final monthKey = '${month.year}-${month.month.toString().padLeft(2, '0')}';
    if (!student.paidMonths.contains(monthKey)) {
      student.paidMonths.add(monthKey);
      await student.save();
      loadData();
    }
  }

  // Search functionality
  List<Student> searchStudents(String query) {
    if (query.isEmpty) return _students;
    
    final lowerQuery = query.toLowerCase();
    return _students.where((student) {
      final batch = _batches.firstWhere(
        (b) => b.id == student.batchId,
        orElse: () => Batch(
          id: '',
          name: '',
          className: '',
          timeSchedule: '',
          createdAt: DateTime.now(),
        ),
      );
      
      return student.name.toLowerCase().contains(lowerQuery) ||
          student.parentPhone.contains(query) ||
          batch.name.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Backup and restore
  Map<String, dynamic> exportData() {
    return {
      'batches': _batches.map((b) => {
        'id': b.id,
        'name': b.name,
        'className': b.className,
        'subject': b.subject,
        'timeSchedule': b.timeSchedule,
        'createdAt': b.createdAt.toIso8601String(),
      }).toList(),
      'students': _students.map((s) => {
        'id': s.id,
        'batchId': s.batchId,
        'name': s.name,
        'parentPhone': s.parentPhone,
        'monthlyFee': s.monthlyFee,
        'paidMonths': s.paidMonths,
        'createdAt': s.createdAt.toIso8601String(),
      }).toList(),
      'exportDate': DateTime.now().toIso8601String(),
    };
  }

  Future<void> importData(Map<String, dynamic> data) async {
    try {
      // Clear existing data
      final batchBox = DatabaseService.getBatchBox();
      final studentBox = DatabaseService.getStudentBox();
      await batchBox.clear();
      await studentBox.clear();

      // Import batches
      final batchesData = data['batches'] as List;
      for (var batchData in batchesData) {
        final batch = Batch(
          id: batchData['id'],
          name: batchData['name'],
          className: batchData['className'],
          subject: batchData['subject'],
          timeSchedule: batchData['timeSchedule'],
          createdAt: DateTime.parse(batchData['createdAt']),
        );
        await DatabaseService.addBatch(batch);
      }

      // Import students
      final studentsData = data['students'] as List;
      for (var studentData in studentsData) {
        final student = Student(
          id: studentData['id'],
          batchId: studentData['batchId'],
          name: studentData['name'],
          parentPhone: studentData['parentPhone'],
          monthlyFee: studentData['monthlyFee'].toDouble(),
          paidMonths: List<String>.from(studentData['paidMonths']),
          createdAt: DateTime.parse(studentData['createdAt']),
        );
        await DatabaseService.addStudent(student);
      }

      loadData();
    } catch (e) {
      throw Exception('Failed to import data: $e');
    }
  }
}
