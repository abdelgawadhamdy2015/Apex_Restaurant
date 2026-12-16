import 'package:apex_restaurant/core/service/api_constants.dart';
import 'package:apex_restaurant/core/shared/model/settings_model.dart';
import 'package:apex_restaurant/core/shared/model/user_setting_model.dart';

import '../../../../core/service/api_error_handler.dart';
import '../../../../core/service/api_result.dart';
import '../../data/models/restaurant_item.dart';
import '../../domain/entities/get_items_request_model.dart';
import '../../domain/usecases/pos_usecases.dart';
import 'pos_event.dart';
import 'pos_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PosBloc extends Bloc<PosEvent, PosState> {
  final GetSettingsUseCase _getSettingsUseCase;
  final GetUserSettingsUseCase _getUserSettingsUseCase;
  final GetMenuCategoriesUseCase _getMenuCategories;
  final GetPosMenuItemsUseCase _itemsByCategoryUseCase;
  final GetFoodAdditivesUseCase _getfoodAdditivesUseCase;
  final CloseRestaurantPosSessionUseCase _closeRestaurantPosSessionUseCase;
  final CurrentRestaurantPosSessionUseCase _currentRestaurantPosSessionUseCase;

  /// Number of items fetched per page for the menu grid (mobile & tablet).
  static const int _itemsPageSize = 20;
  int _itemsRequestId = 0;

  PosBloc({
    required this._getMenuCategories,
    required this._itemsByCategoryUseCase,
    required this._getfoodAdditivesUseCase,
    required this._getSettingsUseCase,
    required this._closeRestaurantPosSessionUseCase,
    required this._currentRestaurantPosSessionUseCase,
    required this._getUserSettingsUseCase,
  }) : super(PosState.initial()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<LoadCategoriesEvent>(_onLoadCategories);
    on<SelectCategoryEvent>(_onSelectCategory);
    on<LogOutEvent>((event, emit) {
      emit(PosState.initial());
    });
    on<LoadItemsEvent>(_onLoadItems);
    on<LoadMoreItemsEvent>(_onLoadMoreItems);
    on<LoadFoodAdditivesEvent>(_onLoadFoodAdditives);
    on<SearchItemsEvent>(_onSearchItems);
    on<ShowToastEvent>(_onShowToast);
    on<DismissToastEvent>(_onDismissToast);
    on<SelectTableEvent>(_onSelectTable);
    on<SelectedNavIndexEvent>((
      SelectedNavIndexEvent event,
      Emitter<PosState> emit,
    ) {
      emit(state.copyWith(selectedNavIndex: event.selectedNavIndex));
    });
    //  Session Handler
    on<CurrentRestaurantPosSessionEvent>(_getCurrentSession);
    on<CloseRestaurantPosSessionEvent>(_onCloseSession);
  }
  Future<void> _getCurrentSession(
    CurrentRestaurantPosSessionEvent event,
    Emitter<PosState> emit,
  ) async {
    emit(state.copyWith(status: PosStatus.loading, clearFetchError: true));

    try {
      final response = await _currentRestaurantPosSessionUseCase();

      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                status: event.openCloseDialog
                    ? PosStatus.closeSession
                    : PosStatus.sessionLoaded,
                clearFetchError: true, // أو حالة نجاح مخصصة عند الرغبة
                currentSessionId: data.id,
                clear: true,
                errorMessage: null,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: PosStatus.error,
              fetchError: PosFetchError.session,
                apiResponse: data,
                errorMessage:
                    data.errorMessageAr ?? data.note ?? 'فشل في إغلاق الجلسة',
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              status: PosStatus.error,
              fetchError: PosFetchError.session,
              errorMessage:
                  errorHandler.apiErrorModel.errorMessageAr ??
                  'خطأ في الاتصال بالخادم عند إغلاق الجلسة',
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PosStatus.error,
              fetchError: PosFetchError.session,
          errorMessage:
              ErrorHandler.handle(e).apiErrorModel.errorMessageAr ??
              'حدث خطأ غير متوقع عند إغلاق الجلسة',
        ),
      );
    }
  }

  Future<void> _onCloseSession(
    CloseRestaurantPosSessionEvent event,
    Emitter<PosState> emit,
  ) async {
    emit(state.copyWith(status: PosStatus.loading));

    try {
      final response = await _closeRestaurantPosSessionUseCase(
        sessionId: event.sessionId,
      );

      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                status: PosStatus.sessionClosed,
                toastMessage: 'تم إغلاق الجلسة بنجاح',
                currentSessionId: null,
                clear: true,
                errorMessage: null,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: PosStatus.error,
                apiResponse: data,
                errorMessage:
                    data.errorMessageAr ?? data.note ?? 'فشل في إغلاق الجلسة',
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              status: PosStatus.error,
              errorMessage:
                  errorHandler.apiErrorModel.errorMessageAr ??
                  'خطأ في الاتصال بالخادم عند إغلاق الجلسة',
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PosStatus.error,
          errorMessage:
              ErrorHandler.handle(e).apiErrorModel.errorMessageAr ??
              'حدث خطأ غير متوقع عند إغلاق الجلسة',
        ),
      );
    }
  }

  Future<void> _onLoadSettings(
    LoadSettingsEvent event,
    Emitter<PosState> emit,
  ) async {
    emit(state.copyWith(status: PosStatus.loading, clearFetchError: true));

    try {
      final (settingsResponse, userSettingsResponse) = await (
        _getSettingsUseCase(),
        _getUserSettingsUseCase(userId: ApiConstants.userId ?? 0),
      ).wait;

      SettingsModel? settings;
      UserSettingModel? userSettings;
      String? errorMessage;

      settingsResponse.when(
        success: (data) {
          if (data.result == 1) {
            settings = data.data;
          } else {
            errorMessage = data.errorMessageAr ?? 'فشل في تحميل الإعدادات';
          }
        },
        failure: (error) {
          errorMessage =
              error.apiErrorModel.errorMessageAr ?? 'خطأ في الاتصال بالخادم';
        },
      );

      userSettingsResponse.when(
        success: (data) {
          if (data.result == 1) {
            userSettings = data.data;
          } else {
            errorMessage ??=
                data.errorMessageAr ?? 'فشل في تحميل إعدادات المستخدم';
          }
        },
        failure: (error) {
          errorMessage ??=
              error.apiErrorModel.errorMessageAr ??
              'خطأ في تحميل إعدادات المستخدم';
        },
      );

      final isSuccess = settings != null && userSettings != null;

      emit(
        state.copyWith(
          status: isSuccess ? PosStatus.loaded : PosStatus.error,
                clearFetchError: true,
          settings: settings,
          userSettingModel: userSettings,
          errorMessage: errorMessage,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PosStatus.error,
              fetchError: PosFetchError.settings,
          errorMessage:
              ErrorHandler.handle(e).apiErrorModel.errorMessageAr ??
              'حدث خطأ غير متوقع عند تحميل الإعدادات',
        ),
      );
    }
  }

  Future<void> _onLoadCategories(
    LoadCategoriesEvent event,
    Emitter<PosState> emit,
  ) async {
    emit(state.copyWith(status: PosStatus.loading, clearFetchError: true));

    try {
      final response = await _getMenuCategories();

      response.when(
        success: (data) {
          if (data.result == 1) {
            final categoriesList = data.data ?? [];
            final firstCategory = categoriesList.isNotEmpty
                ? categoriesList.first
                : null;

            emit(
              state.copyWith(
                status: PosStatus.loaded,
                clearFetchError: true,
                categories: categoriesList,
                selectedCategory: firstCategory,
                errorMessage: null,
              ),
            );

            if (firstCategory != null) {
              add(SelectCategoryEvent(category: firstCategory));
              add(
                LoadItemsEvent(GetItemsRequest(categoryId: firstCategory.id)),
              );
            }
          } else {
            emit(
              state.copyWith(
                status: PosStatus.error,
              fetchError: PosFetchError.categories,
                apiResponse: data,
                errorMessage: data.errorMessageAr ?? 'فشل في تحميل الأقسام',
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              status: PosStatus.error,
              fetchError: PosFetchError.categories,
              errorMessage:
                  errorHandler.apiErrorModel.errorMessageAr ??
                  'خطأ في الاتصال بالخادم',
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PosStatus.error,
              fetchError: PosFetchError.categories,
          errorMessage:
              ErrorHandler.handle(e).apiErrorModel.errorMessageAr ??
              'حدث خطأ غير متوقع عند تحميل الأقسام',
        ),
      );
    }
  }

  Future<void> _onLoadFoodAdditives(
    LoadFoodAdditivesEvent event,
    Emitter<PosState> emit,
  ) async {
    emit(state.copyWith(status: PosStatus.loading, clearFetchError: true));

    try {
      final response = await _getfoodAdditivesUseCase(event.requestModel);
      response.when(
        success: (data) {
          if (data.result == 1) {
            emit(
              state.copyWith(
                status: PosStatus.loaded,
                clearFetchError: true,
                additives: data.data ?? [],
                errorMessage: null,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: PosStatus.error,
              fetchError: PosFetchError.foodAdditives,
                apiResponse: data,
                errorMessage: data.errorMessageAr ?? 'فشل في تحميل الإضافات',
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              status: PosStatus.error,
              fetchError: PosFetchError.foodAdditives,
              errorMessage:
                  errorHandler.apiErrorModel.errorMessageAr ??
                  'خطأ في الاتصال بالخادم',
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: PosStatus.error,
              fetchError: PosFetchError.foodAdditives,
          errorMessage:
              ErrorHandler.handle(e).apiErrorModel.errorMessageAr ??
              'حدث خطأ غير متوقع عند تحميل الإضافات',
        ),
      );
    }
  }

  Future<void> _onLoadItems(
    LoadItemsEvent event,
    Emitter<PosState> emit,
  ) async {
    final isFirstPage = !event.loadMore;
    if (!isFirstPage &&
        (!state.hasMoreItems || state.isLoadingMoreItems)) {
      return;
    }

    final nextPage = isFirstPage ? 1 : state.itemsPageNumber + 1;
    final baseRequest = event.requestModel ?? state.currentItemsRequest;
    final requestWithPaging = GetItemsRequest(
      pageNumber: nextPage,
      pageSize: _itemsPageSize,
      statues: baseRequest?.statues,
      name: baseRequest?.name,
      categoryId: baseRequest?.categoryId,
      companyId: baseRequest?.companyId,
      searchKey: baseRequest?.searchKey,
      itemIds: baseRequest?.itemIds,
    );

    // Keep the currently displayed items when retrying the same filters.
    // A genuinely different search/category still starts with a clean list.
    final previousRequest = state.currentItemsRequest;
    final isSameFilter = previousRequest != null &&
        previousRequest.statues == requestWithPaging.statues &&
        previousRequest.name == requestWithPaging.name &&
        previousRequest.categoryId == requestWithPaging.categoryId &&
        previousRequest.companyId == requestWithPaging.companyId &&
        previousRequest.searchKey == requestWithPaging.searchKey &&
        _sameItemIds(previousRequest.itemIds, requestWithPaging.itemIds);

    if (isFirstPage) {
      emit(
        state.copyWith(
          status: PosStatus.loading,
          currentMenuItems: isSameFilter
              ? state.currentMenuItems
              : const [],
          itemsPageNumber: 1,
          hasMoreItems: true,
          isLoadingMoreItems: false,
        ),
      );
    } else {
      emit(state.copyWith(isLoadingMoreItems: true));
    }

    final requestId = isFirstPage ? ++_itemsRequestId : _itemsRequestId;

    try {
      final response = await _itemsByCategoryUseCase(requestWithPaging);
      if (requestId != _itemsRequestId) return; // stale response

      response.when(
        success: (data) {
          if (data.result == 1) {
            final newItems = data.data ?? [];
            emit(
              state.copyWith(
                status: PosStatus.loaded,
                clearFetchError: true,
                currentMenuItems: isFirstPage
                    ? newItems
                    : [...state.currentMenuItems, ...newItems],
                itemsPageNumber: nextPage,
                hasMoreItems: newItems.length >= _itemsPageSize,
                isLoadingMoreItems: false,
                currentItemsRequest: requestWithPaging,
                errorMessage: null,
              ),
            );
          } else {
            emit(
              state.copyWith(
                status: PosStatus.error,
              fetchError: PosFetchError.menuItems,
                apiResponse: data,
                errorMessage: data.errorMessageAr ?? 'فشل في تحميل المنتجات',
                currentItemsRequest: requestWithPaging,
                isLoadingMoreItems: false,
              ),
            );
          }
        },
        failure: (errorHandler) {
          emit(
            state.copyWith(
              status: PosStatus.error,
              fetchError: PosFetchError.menuItems,
              errorMessage:
                  errorHandler.apiErrorModel.errorMessageAr ??
                  'خطأ في الاتصال بالخادم',
              currentItemsRequest: requestWithPaging,
              isLoadingMoreItems: false,
            ),
          );
        },
      );
    } catch (e) {
      if (requestId != _itemsRequestId) return;
      emit(
        state.copyWith(
          status: PosStatus.error,
              fetchError: PosFetchError.menuItems,
          errorMessage:
              ErrorHandler.handle(e).apiErrorModel.errorMessageAr ??
              'حدث خطأ غير متوقع عند تحميل المنتجات',
          currentItemsRequest: requestWithPaging,
          isLoadingMoreItems: false,
        ),
      );
    }
  }

  bool _sameItemIds(List<int>? first, List<int>? second) {
    if (identical(first, second)) return true;
    if (first == null || second == null) return first == second;
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) return false;
    }
    return true;
  }

  void _onLoadMoreItems(LoadMoreItemsEvent event, Emitter<PosState> emit) {
    add(LoadItemsEvent(state.currentItemsRequest, loadMore: true));
  }

  void _onSelectCategory(SelectCategoryEvent event, Emitter<PosState> emit) {
    emit(
      state.copyWith(
        selectedCategory: event.category,
        additives: event.category.additives,
        currentMenuItems: const [],
      ),
    );

    add(
      LoadItemsEvent(
        GetItemsRequest(
          categoryId: event.category.id == 0 ? null : event.category.id,
          companyId: event.deliveryCompanyId,
        ),
      ),
    );
  }

  Future<RestaurantItem?> fetchItemDetails({
    required GetItemsRequest request,
  }) async {
    try {
      final response = await _itemsByCategoryUseCase(
        GetItemsRequest(
          categoryId: request.categoryId,
          itemIds: request.itemIds,
          companyId: request.companyId,
        ),
      );

      RestaurantItem? result;
      response.when(
        success: (data) {
          final items = data.data ?? [];
          if (items.isNotEmpty) {
            result = items.first;
          }
        },
        failure: (errorHandler) {},
      );
      return result;
    } catch (e) {
      return null;
    }
  }

  bool _areAddonsEqual(List addons1, List addons2) {
    if (addons1.length != addons2.length) return false;
    for (int i = 0; i < addons1.length; i++) {
      if (addons1[i] != addons2[i]) return false;
    }
    return true;
  }

  void _onShowToast(ShowToastEvent event, Emitter<PosState> emit) {
    emit(state.copyWith(toastMessage: event.message));
  }

  void _onDismissToast(DismissToastEvent event, Emitter<PosState> emit) {
    emit(state.copyWith(clearToast: true));
  }

  void _onSelectTable(SelectTableEvent event, Emitter<PosState> emit) {
    emit(state.copyWith(selectedTable: event.table));
  }

  void _onSearchItems(SearchItemsEvent event, Emitter<PosState> emit) {
    final key = event.searchKey.trim();
    final category = state.selectedCategory;
    final restoreCategory = key.isEmpty && category != null && category.id != 0;

    add(
      LoadItemsEvent(
        GetItemsRequest(
          categoryId: restoreCategory ? category.id : null,
          companyId: event.deliveryCompanyId,
          searchKey: key.isEmpty ? null : key,
        ),
      ),
    );
  }
}
