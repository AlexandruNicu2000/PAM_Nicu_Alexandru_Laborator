import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';

abstract class DetailState extends Equatable {
  const DetailState();

  @override
  List<Object?> get props => [];
}

class DetailLoading extends DetailState {}

class DetailLoaded extends DetailState {
  final Product product;
  const DetailLoaded(this.product);

  @override
  List<Object?> get props => [product];
}

class DetailError extends DetailState {
  final String message;
  const DetailError(this.message);

  @override
  List<Object?> get props => [message];
}