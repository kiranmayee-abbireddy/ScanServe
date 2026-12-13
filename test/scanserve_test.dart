import 'package:flutter_test/flutter_test.dart';
import 'package:scanserve/core/utils/currency_formatter.dart';
import 'package:scanserve/core/utils/validators.dart';
import 'package:scanserve/models/cart_item_model.dart';
import 'package:scanserve/models/menu_item_model.dart';
import 'package:scanserve/models/order_model.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats whole numbers without decimals', () {
      expect(CurrencyFormatter.format(110), '₹110');
    });

    test('formats decimal numbers with two decimals', () {
      expect(CurrencyFormatter.format(115.5), '₹115.50');
    });
  });

  group('Validators', () {
    test('pinValidator requires 4 digits', () {
      expect(Validators.pinValidator('123'), isNotNull);
      expect(Validators.pinValidator('abcd'), isNotNull);
      expect(Validators.pinValidator('1234'), isNull);
    });

    test('upiIdValidator checks @ symbol', () {
      expect(Validators.upiIdValidator('invalid'), isNotNull);
      expect(Validators.upiIdValidator('srisai@okaxis'), isNull);
    });
  });

  group('Cart & Order Models', () {
    const dosa = MenuItemModel(
      id: 'masala_dosa',
      categoryId: 'dosas',
      name: 'Ghee Roast Masala Dosa',
      description: 'Crisp dosa',
      price: 110,
      imageUrl: '',
    );

    const extraGhee = AddonOption(
      id: 'extra_ghee',
      name: 'Extra Pure Ghee',
      price: 25,
    );

    test('CartItemModel calculates unitPrice and totalPrice with addons', () {
      const cartItem = CartItemModel(
        cartItemId: 'c1',
        menuItem: dosa,
        selectedAddons: [extraGhee],
        quantity: 2,
      );

      expect(cartItem.unitPrice, 135);
      expect(cartItem.totalPrice, 270);

      final restored = CartItemModel.fromJson(cartItem.toJson());
      expect(restored.totalPrice, 270);
      expect(restored.selectedAddons.first.name, 'Extra Pure Ghee');
    });

    test('OrderItemSnapshot preserves historical price', () {
      const snapshot = OrderItemSnapshot(
        menuItemId: 'masala_dosa',
        name: 'Ghee Roast Masala Dosa',
        basePrice: 110,
        addons: [extraGhee],
        quantity: 3,
      );
      expect(snapshot.unitPrice, 135);
      expect(snapshot.totalPrice, 405);
    });
  });
}
