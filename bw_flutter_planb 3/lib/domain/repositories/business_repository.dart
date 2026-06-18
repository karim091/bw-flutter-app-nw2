// ─────────────────────────────────────────────────────────────────
// Abstract repository interface — domain layer defines the contract.
// Data layer provides the implementation.
// Per Flutter guide: repositories are the bridge between UI and data.
// ─────────────────────────────────────────────────────────────────
import '../entities/business.dart';

abstract class BusinessRepository {
  /// Get the current active business for this player.
  Future<Business?> getBusiness();

  /// Persist updated business state.
  Future<void> saveBusiness(Business business);

  /// Create a new business from wizard selections.
  Future<Business> createBusiness({
    required String name,
    required BusinessType type,
  });

  /// Check if any business exists (for routing).
  Future<bool> hasExistingBusiness();
}