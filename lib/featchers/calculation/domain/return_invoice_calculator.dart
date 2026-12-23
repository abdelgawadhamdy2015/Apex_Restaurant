import 'package:apex_restaurant/featchers/calculation/data/models/calculation_result.dart';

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

  /// Original invoice-discount share for the full sold quantity.
  final double invoiceDiscountShare;

  const ReturnLineInput({
    required this.transactionId,
    required this.unitPrice,
    required this.soldQuantity,
    required this.returnedQuantity,
    this.ownDiscountValue = 0.0,
    this.ownDiscountIsPercentage = false,
    this.isTobacco = false,
    this.invoiceDiscountShare = 0.0,
  });
}

/// بيانات الفاتورة الأصلية (بتتحسب مرة واحدة وقت الاسترجاع).
class ReturnInvoiceContext {
  final bool invoiceDiscountIsVoucher;

  /// Original invoice discount definition. discountNatural == 1 means percentage.
  final double invoiceDiscountValue;
  final bool invoiceDiscountIsPercentage;
  final double maxDiscountValue;

  /// Original invoice items subtotal, before discounts.
  final double originalInvoiceItemsTotal;

  /// تكلفة التوصيل الأصلية (بترجع فقط لو رجّعنا كل شيء).
  final double deliveryCost;

  /// نسبة خدمة الصالة % (مستنتجة من الفاتورة الأصلية).
  final double dineInRatio;

  final bool applyVat;
  final double vatRatio;
  final int decimals;

  const ReturnInvoiceContext({
    this.invoiceDiscountIsVoucher = false,
    this.invoiceDiscountValue = 0.0,
    this.invoiceDiscountIsPercentage = false,
    this.maxDiscountValue = 0.0,
    this.originalInvoiceItemsTotal = 0.0,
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

    // A capped percentage keeps the original capped allocation so removing
    // one line never redistributes its share to the other lines.
    final isOriginalPercentageCapped =
        context.invoiceDiscountIsPercentage &&
        context.maxDiscountValue > 0 &&
        context.originalInvoiceItemsTotal > 0 &&
        context.originalInvoiceItemsTotal * context.invoiceDiscountValue / 100 >
            context.maxDiscountValue;

    // 1) حساب كل سطر مرتجع
    final itemResults = <CalculationItemResult>[];
    var totalOfItems = 0.0;
    var totalItemDiscount = 0.0;
    var totalInvoiceDiscount = 0.0;
    var totalVat = 0.0;
    var totalTobacco = 0.0;

    for (final l in lines) {
      if (l.returnedQuantity <= 0) continue;

      final ratio = l.soldQuantity <= 0
          ? 1.0
          : (l.returnedQuantity / l.soldQuantity).clamp(0.0, 1.0).toDouble();
      final gross = r(l.unitPrice * l.returnedQuantity);
      final ownRaw = l.ownDiscountValue <= 0
          ? 0.0
          : (l.ownDiscountIsPercentage
                ? gross * l.ownDiscountValue / 100
                : l.ownDiscountValue * ratio);
      final own = r(ownRaw).clamp(0.0, gross).toDouble();
      // Uncapped percentage discounts are recalculated against the
      // currently returnable gross amount. Fixed discounts and percentages
      // capped on the original invoice keep their original line allocation.
      final invoiceDiscountRaw =
          context.invoiceDiscountIsPercentage && !isOriginalPercentageCapped
          ? gross * context.invoiceDiscountValue / 100
          : l.invoiceDiscountShare * ratio;
      final share = r(invoiceDiscountRaw).clamp(0.0, gross - own).toDouble();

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

    // 3) الإجماليات: كل الإجماليات الصافية لازم تخصم خصم الصنف وخصم الفاتورة.
    final totalDiscount = totalInvoiceDiscount;
    final totalDiscounts = totalItemDiscount + totalDiscount;
    final netAfterDiscount = (totalOfItems - totalDiscounts)
        .clamp(0.0, double.infinity)
        .toDouble();

    final dineIn = context.dineInRatio > 0
        ? r(netAfterDiscount * context.dineInRatio / 100)
        : 0.0;

    final allReturned = lines.every(
      (l) => l.returnedQuantity >= l.soldQuantity,
    );
    final delivery = allReturned ? context.deliveryCost : 0.0;

    final vatOnTop = priceIncludesVat ? 0.0 : totalVat;
    final net =
        netAfterDiscount +
        totalTobacco +
        dineIn +
        delivery +
        vatOnTop;

    final totalWithoutVat =
        totalOfItems -
        totalDiscounts -
        (priceIncludesVat ? totalVat : 0.0);
    final totalWithVat =
        totalOfItems -
        totalDiscounts +
        totalTobacco +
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
      totalWithoutVAT: totalWithoutVat,
      totalWithVAT: totalWithVat,
      net: net,
    );
  }
}
