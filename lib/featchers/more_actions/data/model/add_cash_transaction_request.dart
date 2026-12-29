import 'package:json_annotation/json_annotation.dart';

part 'add_cash_transaction_request.g.dart';

@JsonSerializable(includeIfNull: false)
class AddCashTransactionRequest {
  @JsonKey(name: "CashAmount")
  final double cashAmount;
  @JsonKey(name: "Signal")
  final int signal;
  final int employeesId;
  @JsonKey(name: "Notes")
  final String? notes;

  AddCashTransactionRequest({
    required this.cashAmount,
    required this.signal,
    required this.employeesId,
    this.notes = "",
  });

  factory AddCashTransactionRequest.fromJson(Map<String, dynamic> json) =>
      _$AddCashTransactionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$AddCashTransactionRequestToJson(this);
}
