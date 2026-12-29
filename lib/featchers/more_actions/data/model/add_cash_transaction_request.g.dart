// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_cash_transaction_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddCashTransactionRequest _$AddCashTransactionRequestFromJson(
  Map<String, dynamic> json,
) => AddCashTransactionRequest(
  cashAmount: (json['CashAmount'] as num).toDouble(),
  signal: (json['Signal'] as num).toInt(),
  employeesId: (json['employeesId'] as num).toInt(),
  notes: json['Notes'] as String? ?? "",
);

Map<String, dynamic> _$AddCashTransactionRequestToJson(
  AddCashTransactionRequest instance,
) => <String, dynamic>{
  'CashAmount': instance.cashAmount,
  'Signal': instance.signal,
  'employeesId': instance.employeesId,
  'Notes': ?instance.notes,
};
