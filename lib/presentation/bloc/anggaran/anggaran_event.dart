import 'package:equatable/equatable.dart';

abstract class AnggaranEvent extends Equatable {
  const AnggaranEvent();

  @override
  List<Object?> get props => [];
}

class LoadAnggaran extends AnggaranEvent {}

class ChangeAnggaranMonth extends AnggaranEvent {
  final DateTime month;
  const ChangeAnggaranMonth(this.month);

  @override
  List<Object?> get props => [month];
}

class SaveAnggaranSettings extends AnggaranEvent {
  final double totalLimit;
  final Map<String, double> categoryLimits;

  const SaveAnggaranSettings({
    required this.totalLimit,
    required this.categoryLimits,
  });

  @override
  List<Object?> get props => [totalLimit, categoryLimits];
}
