import 'package:flutter/foundation.dart';
import '../../../domain/entities/supplier.dart';
import '../../../domain/entities/inventory_item.dart';
import '../../../domain/repositories/inventory_repository.dart';
import '../../../domain/repositories/business_repository.dart';
import '../../../data/services/remote/api_service.dart';

enum PaymentMode { cash, installment }
enum DeliverySpeed { standard, instant }

class CheckoutState {
  final Supplier? supplier;
  final int quantity;
  final PaymentMode paymentMode;
  final DeliverySpeed deliverySpeed;

  const CheckoutState({
    this.supplier,
    this.quantity = 1,
    this.paymentMode = PaymentMode.cash,
    this.deliverySpeed = DeliverySpeed.standard,
  });

  double get goodsTotal => (supplier?.item.price ?? 0) * quantity;
  double get deliveryFee => deliverySpeed == DeliverySpeed.instant
      ? goodsTotal * 0.15 : 0;
  double get installmentFee => paymentMode == PaymentMode.installment
      ? (goodsTotal + deliveryFee) * ((supplier?.installmentFeePct ?? 0) / 100) : 0;
  double get grandTotal => goodsTotal + deliveryFee + installmentFee;
  double get cashNow => paymentMode == PaymentMode.installment
      ? grandTotal * 0.3 : grandTotal;

  CheckoutState copyWith({
    Supplier? supplier, int? quantity,
    PaymentMode? paymentMode, DeliverySpeed? deliverySpeed,
  }) => CheckoutState(
    supplier: supplier ?? this.supplier,
    quantity: quantity ?? this.quantity,
    paymentMode: paymentMode ?? this.paymentMode,
    deliverySpeed: deliverySpeed ?? this.deliverySpeed,
  );
}

class MarketViewModel extends ChangeNotifier {
  final InventoryRepository _invRepo;
  final BusinessRepository _bizRepo;
  final ApiService _api;

  List<Supplier> _suppliers = [];
  List<Supplier> get suppliers => _suppliers;

  CheckoutState _checkout = const CheckoutState();
  CheckoutState get checkout => _checkout;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  MarketViewModel({
    required InventoryRepository inventoryRepo,
    required BusinessRepository businessRepo,
    required ApiService apiService,
  }) : _invRepo = inventoryRepo, _bizRepo = businessRepo, _api = apiService {
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    _isLoading = true;
    notifyListeners();
    final biz = await _bizRepo.getBusiness();
    if (biz != null) {
      _suppliers = await _invRepo.getSuppliers(biz.type.name);
    }
    _isLoading = false;
    notifyListeners();
  }

  void openCheckout(Supplier supplier) {
    _checkout = CheckoutState(supplier: supplier);
    notifyListeners();
  }

  void updateQuantity(int delta) {
    _checkout = _checkout.copyWith(
      quantity: (_checkout.quantity + delta).clamp(1, 10),
    );
    notifyListeners();
  }

  void setPaymentMode(PaymentMode mode) {
    _checkout = _checkout.copyWith(paymentMode: mode);
    notifyListeners();
  }

  void setDeliverySpeed(DeliverySpeed speed) {
    _checkout = _checkout.copyWith(deliverySpeed: speed);
    notifyListeners();
  }

  Future<bool> confirmPurchase() async {
    final biz = await _bizRepo.getBusiness();
    if (biz == null || _checkout.supplier == null) return false;
    if (biz.cash < _checkout.cashNow) return false;

    final updated = biz.copyWith(cash: biz.cash - _checkout.cashNow);
    await _bizRepo.saveBusiness(updated);
    return true;
  }
}