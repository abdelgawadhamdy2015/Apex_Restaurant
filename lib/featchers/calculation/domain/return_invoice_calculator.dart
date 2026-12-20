import 'package:apex_restaurant/featchers/calculation/data/models/calculation_result.dart';
import 'package:apex_restaurant/featchers/cart/presentation/bloc/return_discount_allocator.dart';

/// سطر واحد في المرتجع (صنف أساسي أو إضافة).
class ReturnLineInput {
  final String transactionId;
  final double unitPrice;

  /// الكمية الأصلية المباعة (أساس توزيع الخصم).
  final double soldQuantity;

  /// الكمية المرتجعة فعلاً.
  final double returnedQuantity;

  /// خصم الصنف نفسه (للصنف الأساسي فقط): قيمة ثابتة للكمية الأصلية أو نسبة.
  final double ownDiscountValue;
  final bool ownDiscountIsPercentage;
  final bool isTobacco;

  const ReturnLineInput({
    required this.transactionId,
    required this.unitPrice,
    required this.soldQuantity,
    required this.returnedQuantity,
    this.ownDiscountValue = 0.0,
    this.ownDiscountIsPercentage = false,
    this.isTobacco = false,
  });
}

/// بيانات الفاتورة الأصلية (بتتحسب مرة واحدة وقت الاسترجاع).
class ReturnInvoiceContext {
  /// إجمالي خصم الفاتورة الأصلية (كوبون/ديناميكي/يدوي) كمبلغ ثابت للكميات الأصلية.
  final double invoiceDiscountAmount;
  final bool invoiceDiscountIsVoucher;

  /// تكلفة التوصيل الأصلية (بترجع فقط لو رجّعنا كل شيء).
  final double deliveryCost;

  /// نسبة خدمة الصالة % (مستنتجة من الفاتورة الأصلية).
  final double dineInRatio;

  final bool applyVat;
  final double vatRatio;
  final int decimals;

  const ReturnInvoiceContext({
    this.invoiceDiscountAmount = 0.0,
    this.invoiceDiscountIsVoucher = false,
    this.deliveryCost = 0.0,
    this.dineInRatio = 0.0,
    this.applyVat = false,
    this.vatRatio = 0.0,
    this.decimals = 2,
  });
}

class ReturnInvoiceCalculator {
  const ReturnInvoiceCalculator();

  CalculationResult calculate({
    required List<ReturnLineInput> lines,
    required ReturnInvoiceContext context,
    required bool priceIncludesVat,
  }) {
    if (lines.every((l) => l.returnedQuantity <= 0)) {
      return const CalculationResult();
    }

    double r(double v) {
      var f = 1.0;
      for (var i = 0; i < context.decimals; i++) {
        f *= 10;
      }
      return (v * f).roundToDouble() / f;
    }

    // 1) توزيع الخصم على الفاتورة الأصلية كاملة (بالكميات المباعة)
    final allocation = const ReturnDiscountAllocator().allocate(
      lines: [
        for (final l in lines)
          ReturnDiscountLine(
            key: l.transactionId,
            unitPrice: l.unitPrice,
            soldQuantity: l.soldQuantity,
            ownDiscountValue: l.ownDiscountValue,
            ownDiscountIsPercentage: l.ownDiscountIsPercentage,
          ),
      ],
      invoiceDiscountValue: context.invoiceDiscountAmount,
      invoiceDiscountIsPercentage: false,
    );

    // 2) حساب كل سطر مرتجع
    final itemResults = <CalculationItemResult>[];
    var totalOfItems = 0.0;
    var totalItemDiscount = 0.0;
    var totalInvoiceDiscount = 0.0;
    var totalVat = 0.0;
    var totalTobacco = 0.0;

    for (final l in lines) {
      if (l.returnedQuantity <= 0) continue;

      final a = allocation[l.transactionId] ?? ReturnLineDiscount.none;
      final ratio = l.soldQuantity <= 0
          ? 1.0
          : (l.returnedQuantity / l.soldQuantity).clamp(0.0, 1.0).toDouble();

      final gross = r(l.unitPrice * l.returnedQuantity);
      final own = r(a.ownDiscount * ratio).clamp(0.0, gross).toDouble();
      final share = r(
        a.invoiceShare * ratio,
      ).clamp(0.0, gross - own).toDouble();

      final net = gross - own - share;

      var vat = 0.0;
      if (context.applyVat && context.vatRatio > 0) {
        final v = context.vatRatio;
        vat = r(priceIncludesVat ? net * v / (100 + v) : net * v / 100);
      }

      // ضريبة التبغ = الصافي بعد الخصم (ومن غير الضريبة لو السعر شامل)
      var tobacco = 0.0;
      if (l.isTobacco) {
        tobacco = r(priceIncludesVat ? net - vat : net);
      }

      totalOfItems += gross;
      totalItemDiscount += own;
      totalInvoiceDiscount += share;
      totalVat += vat;
      totalTobacco += tobacco;

      itemResults.add(
        CalculationItemResult(
          transactionID: l.transactionId,
          itemDiscountValue: own,
          spDiscount: share,
          vatValue: vat,
          tobaccoTaxValue: tobacco,
        ),
      );
    }

    // 3) الإجماليات
    final totalDiscount = totalItemDiscount + totalInvoiceDiscount;
    var netAfterDiscount = totalOfItems - totalDiscount;
    if (netAfterDiscount < 0) netAfterDiscount = 0;

    final dineIn = context.dineInRatio > 0
        ? r(netAfterDiscount * context.dineInRatio / 100)
        : 0.0;

    final allReturned = lines.every(
      (l) => l.returnedQuantity >= l.soldQuantity,
    );
    final delivery = allReturned ? context.deliveryCost : 0.0;

    final vatOnTop = priceIncludesVat ? 0.0 : totalVat;

    final net =
        totalOfItems -
        totalDiscount +
        totalTobacco +
        dineIn +
        delivery +
        vatOnTop;

    return CalculationResult(
      items: itemResults,
      totalOfItems: totalOfItems,
      voucherDiscount: context.invoiceDiscountIsVoucher
          ? totalInvoiceDiscount
          : 0.0,
      invoiceDiscount: context.invoiceDiscountIsVoucher
          ? 0.0
          : totalInvoiceDiscount,
      totalItemDiscount: totalItemDiscount,
      totalDiscount: totalDiscount,
      totalVAT: totalVat,
      totalTobbacoTAX: totalTobacco,
      deliveryCost: delivery,
      dineInCost: dineIn,
      totalInvoice: net,
      totalWithoutVAT:
          totalOfItems - totalDiscount - (priceIncludesVat ? totalVat : 0.0),
      totalWithVAT: totalOfItems - totalDiscount + totalTobacco + vatOnTop,
      net: net,
    );
  }
}
