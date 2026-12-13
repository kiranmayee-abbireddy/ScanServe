import 'package:flutter_test/flutter_test.dart';
import 'package:scanserve/core/utils/currency_formatter.dart';
import 'package:scanserve/core/utils/validators.dart';
import 'package:scanserve/models/cart_item_model.dart';
import 'package:scanserve/models/menu_item_model.dart';
import 'package:scanserve/models/order_model.dart';

void main() {
  group('Cart & Order Pricing', () {
    const dosa = MenuItemModel(
      id: 'masala_dosa',
      categoryId: 'dosas',
      name: 'Ghee Roast Masala Dosa',
      description: 'Crispy dosa',
      price: 110,
      imageUrl: '',
      addons: [
        AddonOption(id: 'extra_ghee', name: 'Extra Pure Ghee', price: 25),
        AddonOption(id: 'podi', name: 'Podi', price: 20),
      ],
    );

    test('CartItemModel calculates unitPrice and totalPrice with addons', () {
      const cartItem = CartItemModel(
        cartItemId: 'c1',
        menuItem: dosa,
        selectedAddons: [
          AddonOption(id: 'extra_ghee', name: 'Extra Pure Ghee', price: 25),
        ],
        quantity: 2,
      );

      expect(cartItem.addonsTotal, 25);
      expect(cartItem.unitPrice, 135);
      expect(cartItem.totalPrice, 270);
    });

    test('OrderItemSnapshot preserves historical price', () {
      const snapshot = OrderItemSnapshot(
        menuItemId: 'masala_dosa',
        name: 'Ghee Roast Masala Dosa',
        basePrice: 110,
        addons: [AddonOption(id: 'podi', name: 'Podi', price: 20)],
        quantity: 3,
      );

      expect(snapshot.unitPrice, 130);
      expect(snapshot.totalPrice, 390);
    });
  });

  group('Validators & Formatting', () {
    test('CurrencyFormatter formats INR without decimals for whole numbers', () {
      expect(CurrencyFormatter.format(110), '₹110');
    });

    test('PIN validator enforces 4-digit numeric PIN', () {
      expect(Validators.pinValidator('1234'), isNull);
      expect(Validators.pinValidator('12'), isNotNull);
      expect(Validators.pinValidator('abcd'), isNotNull);
    });

    test('UPI validator checks @ symbol', () {
      expect(Validators.upiIdValidator('srisaitiffin@okaxis'), isNull);
      expect(Validators.upiIdValidator('invalid'), isNotNull);
    });
  });
}
