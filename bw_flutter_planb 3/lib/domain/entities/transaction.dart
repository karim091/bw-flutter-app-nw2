import 'package:equatable/equatable.dart';

class AppTransaction extends Equatable {
  final String id;
  final String title;
  final double amount;
  final DateTime date;

  const AppTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
  });

  bool get isIncome => amount > 0;

  @override List<Object?> get props => [id];
}