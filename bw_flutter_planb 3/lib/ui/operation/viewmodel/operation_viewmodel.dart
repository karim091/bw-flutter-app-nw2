import 'package:flutter/foundation.dart';
import '../../../domain/entities/business.dart';
import '../../../domain/repositories/business_repository.dart';

class OperationViewModel extends ChangeNotifier {
  final BusinessRepository _bizRepo;

  Business? _business;
  Business? get business => _business;
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  OperationViewModel({required BusinessRepository businessRepo})
      : _bizRepo = businessRepo {
    _load();
  }

  Future<void> _load() async {
    _business = await _bizRepo.getBusiness();
    _isLoading = false;
    notifyListeners();
  }

  bool tileIsLocked(int requiredLevel) =>
      (_business?.level ?? 0) < requiredLevel;
}