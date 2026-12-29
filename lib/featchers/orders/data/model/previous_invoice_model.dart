import 'package:json_annotation/json_annotation.dart';

part 'previous_invoice_model.g.dart';

@JsonSerializable()
class PreviousInvoiceModel {
  final int? invoiceId;
  final String? invoiceCode;
  final DateTime? invoiceDate;
  final String? personNameAr;
  final String? personNameEn;
  final double? totalAmount;
  final int? posType;
  @JsonKey(name: "ItemsCount")
  final int? itemsCount;
  const PreviousInvoiceModel({
    this.invoiceId,
    this.invoiceCode,
    this.invoiceDate,
    this.personNameAr,
    this.personNameEn,
    this.totalAmount,
    this.posType,
    this.itemsCount,
  });

  factory PreviousInvoiceModel.fromJson(Map<String, dynamic> json) =>
      _$PreviousInvoiceModelFromJson(json);

  Map<String, dynamic> toJson() => _$PreviousInvoiceModelToJson(this);
}
