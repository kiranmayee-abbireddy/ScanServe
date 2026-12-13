# ScanServe — Table-Side Cafe Ordering & Kitchen Management

ScanServe is a complete, real-time Flutter + Firebase table-side ordering and kitchen management application designed for cafes and restaurants with a refined **Deep Burgundy, Warm Ivory, Cream & Restrained Gold** editorial aesthetic.

## Demo Credentials
- **Demo Customer**: Tap **Demo Customer** → **Enter Demo Table 5**
- **Owner / Kitchen Portal**: Tap **Owner & Kitchen Portal** → PIN **`1234`**

## Architecture
- **State Management**: Riverpod (`flutter_riverpod`)
- **Routing**: GoRouter (`go_router`) with custom fade-slide transitions
- **Backend**: Cloud Firestore (`cloud_firestore`) + Firebase Core (`firebase_core`)
- **Local Persistence**: `shared_preferences` (preserves customer cart & active table across network drops)
- **QR & PDF**: `mobile_scanner`, `qr_flutter`, `pdf`, `printing`
- **Analytics**: `fl_chart`

## Firestore Schema
```
cafes/
  {cafeId}/
    (name, tagline, address, upiId, ownerPin, gstPercentage, isAcceptingOrders, revenuePolicy)
    categories/{categoryId}
    menu_items/{itemId}
    tables/{tableId}
    orders/{orderId}
```

## Firebase Setup Instructions
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com).
2. Add an Android app with package name `com.scanserve.scanserve`.
3. Download `google-services.json` and place it in `android/app/google-services.json`.
4. Enable **Cloud Firestore** in your Firebase console.
5. Deploy `firestore.rules` and `firestore.indexes.json` using Firebase CLI:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```
6. Run the app:
   ```bash
   flutter pub get
   flutter run
   ```
