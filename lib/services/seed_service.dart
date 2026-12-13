import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cafe_config.dart';
import '../models/category_model.dart';
import '../models/menu_item_model.dart';
import '../models/table_model.dart';

class SeedService {
  final FirebaseFirestore _firestore;
  static const String _cafeId = 'maison_roast';

  SeedService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> seedDemoDataIfEmpty() async {
    final cafeRef = _firestore.collection('cafes').doc(_cafeId);
    final cafeDoc = await cafeRef.get();

    if (!cafeDoc.exists) {
      await cafeRef.set(CafeConfig.defaultDemo().toMap());
    }

    final categoriesSnap = await cafeRef.collection('categories').limit(1).get();
    if (categoriesSnap.docs.isEmpty) {
      final batch = _firestore.batch();

      final categories = [
        const CategoryModel(id: 'tiffins', name: 'Classic Tiffins', sortOrder: 1),
        const CategoryModel(id: 'dosas', name: 'Crispy Dosas', sortOrder: 2),
        const CategoryModel(id: 'rice', name: 'Rice & Meals', sortOrder: 3),
        const CategoryModel(id: 'beverages', name: 'Filter Coffee & Chai', sortOrder: 4),
        const CategoryModel(id: 'sweets', name: 'Traditional Sweets', sortOrder: 5),
      ];

      for (final cat in categories) {
        batch.set(cafeRef.collection('categories').doc(cat.id), cat.toMap());
      }

      final menuItems = [
        const MenuItemModel(
          id: 'masala_dosa',
          categoryId: 'dosas',
          name: 'Ghee Roast Masala Dosa',
          description:
              'Golden, crisp fermented rice-lentil crepe roasted in pure cow ghee, filled with spiced potato palya and served with coconut chutney & sambar.',
          price: 110,
          imageUrl:
              'https://images.unsplash.com/photo-1668236543090-82eba5ee5976?auto=format&fit=crop&w=800&q=80',
          isVeg: true,
          isBestseller: true,
          prepTimeMinutes: 10,
          addons: [
            AddonOption(id: 'extra_ghee', name: 'Extra Pure Ghee', price: 25),
            AddonOption(id: 'podi_gunpowder', name: 'Milagai Podi Sprinkle', price: 20),
            AddonOption(id: 'extra_chutney', name: 'Extra Coconut Chutney', price: 15),
          ],
        ),
        const MenuItemModel(
          id: 'idli_vada',
          categoryId: 'tiffins',
          name: 'Mallige Idli & Medu Vada',
          description:
              'Two pillowy-soft steamed rice cakes paired with one crispy lentil vada, served with piping hot tiffin sambar and two chutneys.',
          price: 85,
          imageUrl:
              'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?auto=format&fit=crop&w=800&q=80',
          isVeg: true,
          isBestseller: true,
          prepTimeMinutes: 6,
          addons: [
            AddonOption(id: 'ghee_podi', name: 'Ghee & Podi Dip', price: 30),
            AddonOption(id: 'extra_vada', name: 'Add 1 Medu Vada', price: 35),
          ],
        ),
        const MenuItemModel(
          id: 'pongal',
          categoryId: 'tiffins',
          name: 'Ven Pongal',
          description:
              'Comforting slow-cooked rice and moong dal tempered with crushed black pepper, cumin, curry leaves, cashews, and pure ghee.',
          price: 90,
          imageUrl:
              'https://images.unsplash.com/photo-1630383249896-424e482df921?auto=format&fit=crop&w=800&q=80',
          isVeg: true,
          prepTimeMinutes: 8,
          addons: [
            AddonOption(id: 'extra_cashew', name: 'Extra Roasted Cashews', price: 25),
            AddonOption(id: 'extra_ghee_pongal', name: 'Extra Ghee Drizzle', price: 20),
          ],
        ),
        const MenuItemModel(
          id: 'mysore_masala',
          categoryId: 'dosas',
          name: 'Mysore Masala Dosa',
          description:
              'Crisp dosa layered with fiery red garlic-chilli chutney, stuffed with aloo masala and topped with a dollop of butter.',
          price: 125,
          imageUrl:
              'https://images.unsplash.com/photo-1694849789325-914b71ab4075?auto=format&fit=crop&w=800&q=80',
          isVeg: true,
          isBestseller: true,
          prepTimeMinutes: 12,
          addons: [
            AddonOption(id: 'cheese_add', name: 'Grated Cheese', price: 35),
            AddonOption(id: 'extra_butter', name: 'Extra Butter', price: 20),
          ],
        ),
        const MenuItemModel(
          id: 'bisi_bele_bath',
          categoryId: 'rice',
          name: 'Bisi Bele Bath',
          description:
              'Traditional Karnataka spiced rice and lentil medley cooked with seasonal vegetables, tamarind, and house-roasted masala, topped with boondi.',
          price: 115,
          imageUrl:
              'https://images.unsplash.com/photo-1596797038530-2c107229654b?auto=format&fit=crop&w=800&q=80',
          isVeg: true,
          prepTimeMinutes: 10,
          addons: [
            AddonOption(id: 'extra_boondi', name: 'Extra Khara Boondi', price: 15),
            AddonOption(id: 'raita', name: 'Onion Raita', price: 25),
          ],
        ),
        const MenuItemModel(
          id: 'filter_coffee',
          categoryId: 'beverages',
          name: 'Madras Filter Coffee',
          description:
              '80:20 Chikmagalur Arabica & chicory decoction frothed with farm-fresh milk, served piping hot in a traditional brass davara-tumbler.',
          price: 45,
          imageUrl:
              'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=800&q=80',
          isVeg: true,
          isBestseller: true,
          prepTimeMinutes: 4,
          addons: [
            AddonOption(id: 'less_sugar', name: 'Less Sugar', price: 0),
            AddonOption(id: 'strong_decoction', name: 'Extra Strong Decoction', price: 10),
          ],
        ),
        const MenuItemModel(
          id: 'masala_chai',
          categoryId: 'beverages',
          name: 'Ginger Cardamom Chai',
          description:
              'Assam CTC tea simmered with crushed fresh ginger, green cardamom pods, and creamy milk.',
          price: 40,
          imageUrl:
              'https://images.unsplash.com/photo-1561336313-0bd5e0b27ec8?auto=format&fit=crop&w=800&q=80',
          isVeg: true,
          prepTimeMinutes: 5,
          addons: [
            AddonOption(id: 'no_sugar', name: 'No Sugar', price: 0),
          ],
        ),
        const MenuItemModel(
          id: 'kesari_bath',
          categoryId: 'sweets',
          name: 'Pineapple Kesari Bath',
          description:
              'Melt-in-the-mouth roasted semolina dessert infused with saffron strands, ripe pineapple chunks, and ghee-roasted cashews.',
          price: 65,
          imageUrl:
              'https://images.unsplash.com/photo-1601050690597-df0568f70950?auto=format&fit=crop&w=800&q=80',
          isVeg: true,
          prepTimeMinutes: 5,
          addons: [],
        ),
      ];

      for (final item in menuItems) {
        batch.set(cafeRef.collection('menu_items').doc(item.id), item.toMap());
      }

      for (int i = 1; i <= 8; i++) {
        final table = TableModel(
          id: 'table_$i',
          tableNumber: i,
          label: 'Table $i',
          capacity: i <= 4 ? 2 : 4,
        );
        batch.set(cafeRef.collection('tables').doc(table.id), table.toMap());
      }

      await batch.commit();
    }
  }
}
