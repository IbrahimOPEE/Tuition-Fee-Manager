import 'package:hive_flutter/hive_flutter.dart';
import '../models/batch.dart';
import '../models/student.dart';

class DatabaseService {
  static const String batchBoxName = 'batches';
  static const String studentBoxName = 'students';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(BatchAdapter());
    Hive.registerAdapter(StudentAdapter());
    
    // Open boxes
    await Hive.openBox<Batch>(batchBoxName);
    await Hive.openBox<Student>(studentBoxName);
  }

  static Box<Batch> getBatchBox() => Hive.box<Batch>(batchBoxName);
  static Box<Student> getStudentBox() => Hive.box<Student>(studentBoxName);

  // Batch operations
  static Future<void> addBatch(Batch batch) async {
    final box = getBatchBox();
    await box.put(batch.id, batch);
  }

  static Future<void> deleteBatch(String batchId) async {
    final box = getBatchBox();
    await box.delete(batchId);
    
    // Delete all students in this batch
    final studentBox = getStudentBox();
    final studentsToDelete = studentBox.values
        .where((student) => student.batchId == batchId)
        .toList();
    
    for (var student in studentsToDelete) {
      await student.delete();
    }
  }

  static List<Batch> getAllBatches() {
    return getBatchBox().values.toList();
  }

  // Student operations
  static Future<void> addStudent(Student student) async {
    final box = getStudentBox();
    await box.put(student.id, student);
  }

  static Future<void> deleteStudent(String studentId) async {
    final box = getStudentBox();
    await box.delete(studentId);
  }

  static List<Student> getStudentsByBatch(String batchId) {
    return getStudentBox()
        .values
        .where((student) => student.batchId == batchId)
        .toList();
  }

  static List<Student> getAllStudents() {
    return getStudentBox().values.toList();
  }
}
