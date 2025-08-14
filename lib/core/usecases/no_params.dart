import 'package:equatable/equatable.dart';

/// Represents a use case that requires no parameters
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object> get props => [];
}
