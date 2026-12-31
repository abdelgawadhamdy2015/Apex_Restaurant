import '../../../../core/shared/entity/base_request.dart';

class GetFloorsRequest extends BaseRequest {
  final String? id;
  final int? branchID;
  final int? status;
  const GetFloorsRequest({
    super.pageNumber,
    super.pageSize,
    super.name,
    this.id,
    this.branchID,
    this.status,
  });

  @override
  Map<String, dynamic> toJson() {
    return {
      ...super.toJson(),
      if (id != null) 'id': id,
      if (branchID != null) "BranchID": branchID,
      if (status != null) "Status": status,
    };
  }

  @override
  List<Object?> get props => [...super.props, id];
}
