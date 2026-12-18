
import 'package:cloud_functions/cloud_functions.dart';

class CloudFunctionsService {
  late final FirebaseFunctions _functions;

  CloudFunctionsService({bool useEmulator = true}) {
    _functions = FirebaseFunctions.instanceFor(region: 'asia-southeast2');

    if (useEmulator) {
      _functions.useFunctionsEmulator('127.0.0.1', 5001);
    }
  }

  // Menguji koneksi Cloud Functions.
  Future<Map<String, dynamic>> testConnection() async {
    final callable = _functions.httpsCallable('testConnection');

    final result = await callable.call();

    return Map<String, dynamic>.from(result.data);
  }

  // Membuat occurrence berdasarkan jadwal aktivitas.
  Future<Map<String, dynamic>> generateOccurrences() async {
    final callable = _functions.httpsCallable('generateOccurrences');

    final result = await callable.call();

    return Map<String, dynamic>.from(result.data);
  }

  // Menyelesaikan aktivitas dan memberikan EXP.
  Future<Map<String, dynamic>> completeActivity(String occurrenceId) async {
    final callable = _functions.httpsCallable('completeActivity');

    final result = await callable.call({'occurrenceId': occurrenceId});

    return Map<String, dynamic>.from(result.data);
  }

  // Mengevaluasi Discipline Score dan Rank pengguna.
  Future<Map<String, dynamic>> evaluateUserDiscipline() async {
    final callable = _functions.httpsCallable('evaluateUserDiscipline');

    final result = await callable.call();

    return Map<String, dynamic>.from(result.data);
  }
}
