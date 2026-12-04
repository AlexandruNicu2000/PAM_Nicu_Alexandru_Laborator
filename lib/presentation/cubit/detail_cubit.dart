import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_product_details.dart';
import 'detail_state.dart';

class DetailCubit extends Cubit<DetailState> {
  final GetProductDetails getProductDetails;

  DetailCubit({required this.getProductDetails}) : super(DetailLoading());

  Future<void> loadDetails(Product initialProduct) async {
    emit(DetailLoading());
    try {
      final detailedProduct = await getProductDetails(initialProduct);
      emit(DetailLoaded(detailedProduct));
    } catch (e) {
      emit(DetailError(e.toString()));
    }
  }
}