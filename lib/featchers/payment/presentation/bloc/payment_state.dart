import 'package:apex_restaurant/core/shared/model/print_kitchen_response.dart';
import 'package:apex_restaurant/core/shared/model/return_response.dart';
import 'package:apex_restaurant/featchers/payment/data/model/payment_method_response_model.dart';

import '../../data/model/payment_request_model.dart';
import '../../data/model/payment_success_model.dart';
import '../../data/model/success_response_model.dart';
import 'package:equatable/equatable.dart';

enum PaymentStatus { initial, loading, success, paymentMethodLoaded, error }

class PaymentState extends Equatable {
  final PaymentStatus status;
  final double totalAmount;
  final double paidAmount;
  final PaymentMethodType selectedMethod;
  final String referenceNumber;
  final Map<int, double> splitAmounts;
  final PaymentSuccessModel? successModel;
  final SuccessResponseModel? successResponseModel;
  final String? errorMessage;
  final List<PaymentMethodResponseModel>? paymentMethods;
  final PrintKitchenResponse? printKitchenResponse;
  final ReturnResponseData? partialReturnResponseData;
  final PrintResponseData? printResponseData;
  final bool? isFullReturn;
  final List<int>? additionData;
  const PaymentState({
    this.status = PaymentStatus.initial,
    this.totalAmount = 0.0,
    this.paidAmount = 0.0,
    this.selectedMethod = PaymentMethodType.cash,
    this.referenceNumber = '',
    this.splitAmounts = const {},
    this.successModel,
    this.errorMessage,
    this.successResponseModel,
    this.paymentMethods,
    this.printKitchenResponse,
    this.partialReturnResponseData,
    this.printResponseData,
    this.isFullReturn,
    this.additionData,
  });

  double get remainingAmount =>
      (totalAmount - paidAmount) > 0 ? (totalAmount - paidAmount) : 0.0;

  PaymentState copyWith({
    PaymentStatus? status,
    double? totalAmount,
    double? paidAmount,
    PaymentMethodType? selectedMethod,
    String? referenceNumber,
    Map<int, double>? splitAmounts,
    PaymentSuccessModel? successModel,
    SuccessResponseModel? successResponseModel,
    String? errorMessage,
    List<PaymentMethodResponseModel>? paymentMethods,
    PrintKitchenResponse? printKitchenResponse,
    ReturnResponseData? partialReturnResponseData,
    PrintResponseData? printResponseData,
    bool? isFullReturn,
    bool clearMessage = false,
    bool clearSuccessModel = false,
    List<int>? additionData,
  }) {
    return PaymentState(
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      selectedMethod: selectedMethod ?? this.selectedMethod,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      splitAmounts: splitAmounts ?? this.splitAmounts,
      successModel: clearSuccessModel
          ? null
          : (successModel ?? this.successModel),
      successResponseModel: successResponseModel ?? this.successResponseModel,
      paymentMethods: paymentMethods ?? this.paymentMethods,
      printKitchenResponse: printKitchenResponse ?? this.printKitchenResponse,
      partialReturnResponseData:
          partialReturnResponseData ?? this.partialReturnResponseData,
      printResponseData: printResponseData ?? this.printResponseData,
      isFullReturn: isFullReturn ?? this.isFullReturn,
      errorMessage: clearMessage ? null : (errorMessage ?? this.errorMessage),
      additionData: additionData,
    );
  }

  @override
  List<Object?> get props => [
    status,
    totalAmount,
    paidAmount,
    selectedMethod,
    referenceNumber,
    splitAmounts,
    successModel,
    errorMessage,
    paymentMethods,
    successResponseModel,
    printKitchenResponse,
    partialReturnResponseData,
    printResponseData,
    isFullReturn,
  ];
}
