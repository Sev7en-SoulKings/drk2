import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/native_auth_datasource.dart';
import '../../domain/entities/account_request.dart';
import '../../domain/entities/user.dart';

class RequestNotifier extends StateNotifier<AsyncValue<List<AccountRequest>>> {
  final NativeAuthDataSource _dataSource;

  RequestNotifier(this._dataSource) : super(const AsyncValue.loading()) {
    getRequests();
  }

  Future<void> getRequests() async {
    state = const AsyncValue.loading();
    try {
      final requests = await _dataSource.getAccountRequests();
      state = AsyncValue.data(requests);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> submitRequest({
    required String fullName,
    required UserRole role,
    required DateTime dateOfBirth,
    required String gender,
    required bool isMarried,
    String? partnerStatus,
    required bool hasChildren,
    required int childrenCount,
  }) async {
    try {
      await _dataSource.addAccountRequest(
        fullName: fullName,
        role: role,
        dateOfBirth: dateOfBirth,
        gender: gender,
        isMarried: isMarried,
        partnerStatus: partnerStatus,
        hasChildren: hasChildren,
        childrenCount: childrenCount,
      );
      await getRequests();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> removeRequest(String id) async {
    try {
      await _dataSource.deleteAccountRequest(id);
      await getRequests();
    } catch (e) {
      // Handle error
    }
  }
}

final requestNotifierProvider =
    StateNotifierProvider<RequestNotifier, AsyncValue<List<AccountRequest>>>((ref) {
  return RequestNotifier(NativeAuthDataSource());
});
