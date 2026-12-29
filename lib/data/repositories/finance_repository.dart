import 'package:luma_finanzas/data/services/local_storage_service.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';

/// Single source of truth for finance data.
/// Uses instant local persistence today and exposes clean async boundaries
/// ready for optional Firebase Firestore cloud synchronization.
class FinanceRepository {
  FinanceRepository({required this._storage});

  final LocalStorageService _storage;

  Future<FinanceSnapshot> loadOrInitialize() async {
    final existing = await _storage.loadSnapshot();
    if (existing != null && existing.accounts.isNotEmpty) {
      return existing;
    }
    final starter = _storage.buildStarterSnapshot();
    await _storage.saveSnapshot(starter);
    return starter;
  }

  Future<void> save(FinanceSnapshot snapshot) => _storage.saveSnapshot(snapshot);

  Future<FinanceSnapshot> resetToDemoData() async {
    await _storage.clearSnapshot();
    final starter = _storage.buildStarterSnapshot();
    await _storage.saveSnapshot(starter);
    return starter;
  }

  String exportCsv(
    List<FinanceTransaction> transactions,
    List<FinanceAccount> accounts,
  ) {
    return _storage.exportTransactionsToCsv(transactions, accounts);
  }

  String exportJson(FinanceSnapshot snapshot) {
    return _storage.exportSnapshotToJson(snapshot);
  }

  FinanceSnapshot? parseJson(String rawJson) {
    return _storage.parseSnapshotFromJson(rawJson);
  }
}
