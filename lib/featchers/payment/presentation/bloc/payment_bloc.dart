import 'dart:async';
import 'package:apex_restaurant/core/service/api_error_handler.dart';
import 'package:apex_restaurant/core/shared/language_service/language_service.dart';
import 'package:apex_restaurant/core/shared/usescase/shared_usescase.dart';
import 'package:apex_restaurant/core/shared/model/return_response.dart';
import 'package:apex_restaurant/featchers/payment/data/model/payment_request_model.dart';
import 'package:apex_restaurant/featchers/payment/domain/helpers/payment_helper.dart';
import '../../../../core/service/api_result.dart';
import '../../data/model/payment_success_model.dart';
import '../../domain/usecase/process_payment_usecase.dart';
import 'payment_event.dart';
import 'payment_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final SavePaymentRestaurantPosInvoiceUseCase processPaymentUseCase;
  final PaymentMethodsUseCase paymentMethodsUseCase;
  final SaveRestaurantPosReturnInvoiceUseCase
  saveRestaurantPosReturnInvoiceUseCase;
  final LanguageService languageService;
  PaymentBloc({
    required this.processPaymentUseCase,
    required this.paymentMethodsUseCase,
    required this.saveRestaurantPosReturnInvoiceUseCase,
    required this.languageService,
    // required this.printKitchenUseCase,
  }) : super(const PaymentState()) {
    on<InitializePaymentEvent>(_onInitializePayment);
    on<ChangePaymentMethodEvent>(_onChangePaymentMethod);
    on<SaveRestaurantPosPartialReturnInvoiceEvent>(
      _saveRestaurantPosPartialReturnInvoice,
    );
    //on<PrintKitchenPaymentEvent>(_printKitchen);
    on<UpdatePaidAmountEvent>(_onUpdatePaidAmount);
    on<UpdateReferenceNumberEvent>(_onUpdateReferenceNumber);
    on<UpdateSplitAmountEvent>(_onUpdateSplitAmount);
    on<SubmitPaymentEvent>(_onSubmitPayment);
    on<ClearPaymentEvent>((event, emit) {
      emit(state.copyWith(status: PaymentStatus.initial, successModel: null));
    });
    on<FetchPaymentMethodsEvent>(_onFetchPaymentMethods);
  }

  void _onInitializePayment(
    InitializePaymentEvent event,
    Emitter<PaymentState> emit,
  ) {
    emit(
      state.copyWith(
        status: PaymentStatus.initial,
        totalAmount: event.totalAmount,
        paidAmount: event.totalAmount,
        splitAmounts: {},
      ),
    );
  }

  void _onChangePaymentMethod(
    ChangePaymentMethodEvent event,
    Emitter<PaymentState> emit,
  ) {
    emit(
      state.copyWith(
        selectedMethod: event.method,
        paidAmount: event.method == PaymentMethodType.split
            ? state.splitAmounts.values.fold(
                0.0,
                (sum, amount) => sum! + amount,
              )
            : state.totalAmount,
      ),
    );
  }

  void _onUpdatePaidAmount(
    UpdatePaidAmountEvent event,
    Emitter<PaymentState> emit,
  ) {
    emit(state.copyWith(paidAmount: event.amount));
  }

  void _onUpdateReferenceNumber(
    UpdateReferenceNumberEvent event,
    Emitter<PaymentState> emit,
  ) {
    emit(state.copyWith(referenceNumber: event.refNumber));
  }

  void _onUpdateSplitAmount(
    UpdateSplitAmountEvent event,
    Emitter<PaymentState> emit,
  ) {
    final updatedMap = Map<int, double>.from(state.splitAmounts);
    updatedMap[event.paymentMethodId] = event.amount;
    emit(state.copyWith(splitAmounts: updatedMap));
    add(
      UpdatePaidAmountEvent(
        updatedMap.values.fold(0.0, (sum, amount) => sum + amount),
      ),
    );
  }

  Future<void> _saveRestaurantPosPartialReturnInvoice(
    SaveRestaurantPosPartialReturnInvoiceEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.loading));

    try {
      final response = await saveRestaurantPosReturnInvoiceUseCase(
        request: event.request,
      );
      response.when(
        success: (data) {
          if (data?.result == 1) {
            emit(
              state.copyWith(
                partialReturnResponseData: data?.data,
                printResponseData: data?.printingData ?? PrintResponseData(),
                status: PaymentStatus.success,
                // isFullReturn: true,
                errorMessage: null,
                clearMessage: true,
                successModel: null,
                clearSuccessModel: true,
              ),
            );
          } else {
            emit(
              state.copyWith(
                errorMessage: data?.errorMessageAr,
                status: PaymentStatus.error,
                isFullReturn: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              errorMessage: errorHandler.apiErrorModel.errorMessageAr,
              status: PaymentStatus.error,
              isFullReturn: false,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          errorMessage: ErrorHandler.handle(e).apiErrorModel.errorMessageAr,
          status: PaymentStatus.error,
          isFullReturn: false,
        ),
      );
    }
  }

  Future<void> _onSubmitPayment(
    SubmitPaymentEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.loading));

    // Submit complete SaveRestaurantPosInvoiceRequest to UseCase
    final result = await processPaymentUseCase(event.invoiceRequest);
    result.when(
      success: (response) {
        if (response.result != 1) {
          final errorMessage = PaymentErrorHelper.getUnavailableItemsMessage(
            additionData: response.additionData ?? [],
            items: event.invoiceRequest.items,
            isArabic: languageService.currentLanguageCode == 'ar',
            fallbackMessage: languageService.currentLanguageCode == 'ar'
                ? response.errorMessageAr ??
                      'فشلت عملية الدفع. يرجى المحاولة مرة أخرى.'
                : response.errorMessageEn ??
                      'Payment failed. Please try again.',
          );
          emit(
            state.copyWith(
              additionData: response.additionData,
              status: PaymentStatus.error,
              errorMessage: errorMessage,
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            status: PaymentStatus.success,
            successResponseModel: response.data,
            successModel: PaymentSuccessModel(
              orderNumber: response.result?.toString() ?? '',
              invoiceNumber: "",
              totalPaid: event.invoiceRequest.invoice.paidAmount,
              paymentMethodName: event.invoiceRequest.payments.isNotEmpty
                  ? event.invoiceRequest.payments.first.paymentMethodId
                        .toString()
                  : "",
              transactionTime: DateTime.now(),
              items: event.invoiceRequest.items
                  .map(
                    (item) => OrderItemModel(
                      name: item.itemNameAr.toString(),
                      quantity: item.quantity.toInt(),
                      price: item.price,
                    ),
                  )
                  .toList(),
            ),
          ),
        );
      },
      failure: (error) {
        emit(
          state.copyWith(
            status: PaymentStatus.error,
            errorMessage:
                error.apiErrorModel.errorMessageAr ??
                'فشلت عملية الدفع. يرجى المحاولة مرة أخرى.',
          ),
        );
      },
    );
  }

  FutureOr<void> _onFetchPaymentMethods(
    FetchPaymentMethodsEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(state.copyWith(status: PaymentStatus.loading));
    try {
      final result = await paymentMethodsUseCase();

      result.when(
        success: (response) {
          if (response.result != 1) {
            emit(
              state.copyWith(
                status: PaymentStatus.error,
                errorMessage:
                    response.errorMessageAr ??
                    'فشلت عملية جلب طرق الدفع. يرجى المحاولة مرة أخرى.',
              ),
            );
            return;
          }
          emit(
            state.copyWith(
              status: PaymentStatus.paymentMethodLoaded,
              paymentMethods: response.data ?? [],
            ),
          );
        },
        failure: (error) {
          emit(
            state.copyWith(
              status: PaymentStatus.error,
              errorMessage:
                  error.apiErrorModel.errorMessageAr ??
                  'فشلت عملية جلب طرق الدفع. يرجى المحاولة مرة أخرى.',
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PaymentStatus.error,
          errorMessage: 'فشلت عملية جلب طرق الدفع. يرجى المحاولة مرة أخرى.',
        ),
      );
    }
  }

  // Future<void> _printKitchen(
  //   PrintKitchenPaymentEvent event,
  //   Emitter<PaymentState> emit,
  // ) async {
  //   emit(state.copyWith(status: PaymentStatus.loading));
  //   try {
  //     final response = await printKitchenUseCase(request: event.request);
  //     response.when(
  //       success: (data) {
  //         if (data.result == 1) {
  //           emit(
  //             state.copyWith(
  //               status: PaymentStatus.success,
  //               printKitchenResponse: data.data,
  //               errorMessage: data.errorMessageAr,
  //             ),
  //           );
  //         }
  //       },
  //       failure: (error) {
  //         emit(
  //           state.copyWith(
  //             status: PaymentStatus.error,
  //             errorMessage: error.apiErrorModel.errorMessageAr,
  //           ),
  //         );
  //       },
  //     );
  //   } catch (e) {
  //     emit(
  //       state.copyWith(
  //         status: PaymentStatus.error,
  //         errorMessage: 'فشلت عملية جلب طرق الدفع. يرجى المحاولة مرة أخرى.',
  //       ),
  //     );
  //   }
  // }
}
