import 'package:apex_restaurant/featchers/calculation/domain/return_invoice_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = ReturnInvoiceCalculator();
  const context = ReturnInvoiceContext(invoiceDiscountIsVoucher: false);

  test(
    'does not redistribute a removed item original invoice discount share',
    () {
      final result = calculator.calculate(
        lines: const [
          ReturnLineInput(
            transactionId: 'B',
            unitPrice: 100,
            soldQuantity: 1,
            returnedQuantity: 1,
            invoiceDiscountShare: 20,
          ),
        ],
        context: context,
        priceIncludesVat: false,
      );

      // Item A's original share (10) is not reassigned to item B.
      expect(result.invoiceDiscount, 20);
      expect(result.totalDiscount, 20);
      expect(result.net, 80);
    },
  );

  test(
    'returns only the proportional original share for a partial quantity',
    () {
      final result = calculator.calculate(
        lines: const [
          ReturnLineInput(
            transactionId: 'A',
            unitPrice: 100,
            soldQuantity: 4,
            returnedQuantity: 2,
            invoiceDiscountShare: 40,
          ),
        ],
        context: context,
        priceIncludesVat: false,
      );

      expect(result.invoiceDiscount, 20);
      expect(result.totalDiscount, 20);
      expect(result.net, 180);
    },
  );

  test(
    'keeps item discount separate from original invoice discount share',
    () {
      final result = calculator.calculate(
        lines: const [
          ReturnLineInput(
            transactionId: 'A',
            unitPrice: 100,
            soldQuantity: 2,
            returnedQuantity: 1,
            ownDiscountValue: 20,
            invoiceDiscountShare: 10,
          ),
        ],
        context: context,
        priceIncludesVat: false,
      );

      expect(result.totalItemDiscount, 10);
      expect(result.invoiceDiscount, 5);
      expect(result.totalDiscount, 15);
      expect(result.net, 85);
      expect(result.totalInvoice, 85);
      expect(result.totalWithoutVAT, 85);
      expect(result.totalWithVAT, 85);
    },
  );
}
