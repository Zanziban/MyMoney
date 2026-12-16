import 'package:equatable/equatable.dart';

abstract class StatistikEvent extends Equatable {
  const StatistikEvent();

  @override
  List<Object?> get props => [];
}

class LoadStatistik extends StatistikEvent {}

class ChangeStatistikMonth extends StatistikEvent {
  final DateTime month;
  const ChangeStatistikMonth(this.month);

  @override
  List<Object?> get props => [month];
}
