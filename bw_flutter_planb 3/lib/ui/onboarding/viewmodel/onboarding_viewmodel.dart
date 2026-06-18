// ─────────────────────────────────────────────────────────────────
// OnboardingViewModel — manages wizard state + business creation
// Per Flutter guide: ViewModel = ChangeNotifier with commands
// ─────────────────────────────────────────────────────────────────
import 'package:flutter/foundation.dart';
import '../../../domain/entities/business.dart';
import '../../../domain/repositories/business_repository.dart';

enum WizardStep { pickType, nameInput, confirm }

enum OnboardingStatus { idle, loading, success, error }

class OnboardingViewModel extends ChangeNotifier {
  final BusinessRepository _businessRepo;

  OnboardingViewModel({required BusinessRepository businessRepo})
      : _businessRepo = businessRepo;

  // ── State ────────────────────────────────────────────────────
  WizardStep _step = WizardStep.pickType;
  BusinessType? _selectedType;
  String _businessName = '';
  OnboardingStatus _status = OnboardingStatus.idle;
  String? _errorMessage;
  Business? _createdBusiness;

  // ── Getters (exposed to View) ────────────────────────────────
  WizardStep get step => _step;
  BusinessType? get selectedType => _selectedType;
  String get businessName => _businessName;
  OnboardingStatus get status => _status;
  String? get errorMessage => _errorMessage;
  Business? get createdBusiness => _createdBusiness;
  bool get isLoading => _status == OnboardingStatus.loading;

  // ── Commands (called by View) ────────────────────────────────

  /// User tapped a business type card
  void pickType(BusinessType type) {
    _selectedType = type;
    _businessName = 'My ${type.displayName}'; // default name
    _step = WizardStep.nameInput;
    notifyListeners();
  }

  /// User changed the name input field
  void updateName(String name) {
    _businessName = name.isEmpty
        ? 'My ${_selectedType?.displayName ?? "Business"}'
        : name;
    // No notifyListeners — TextField manages its own display state
  }

  void goBack() {
    if (_step == WizardStep.nameInput) {
      _step = WizardStep.pickType;
      notifyListeners();
    }
  }

  /// User confirms — creates business in repository
  Future<void> createBusiness() async {
    if (_selectedType == null) return;
    _status = OnboardingStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // businessRepo.createBusiness stores locally.
      // When backend integration is added, pass:
      //   type_key: _selectedType!.toApiKey   ← e.g. 'coffee', not 'coffeeShop'
      //   icon:      _selectedType!.icon        ← emoji
      //   color_hex: _selectedType!.colorHex    ← e.g. '#FFAA00'
      //   starting_cash: _selectedType!.startingCapital
      _createdBusiness = await _businessRepo.createBusiness(
        name: _businessName.trim().isEmpty
            ? 'My ${_selectedType!.displayName}'
            : _businessName.trim(),
        type: _selectedType!,
      );
      _status = OnboardingStatus.success;
    } catch (e) {
      _status = OnboardingStatus.error;
      _errorMessage = e.toString();
    }
    notifyListeners();
  }

  void reset() {
    _step = WizardStep.pickType;
    _selectedType = null;
    _businessName = '';
    _status = OnboardingStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }
}