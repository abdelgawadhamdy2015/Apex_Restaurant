import '../../data/models/calculation_requests.dart';
import '../../data/models/calculation_result.dart';
import '../repositories/calculation_repository.dart';

class RemoveCalculationItemUsecase {
  final CalculationRepository repository;

  RemoveCalculationItemUsecase(this.repository);

  Future<CalculationResult?> call({required RemoveItemRequest request}) {
    return repository.removeItem(request);
  }
}
