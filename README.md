<p align="center">
  <img src="assets/readme/scanserve_banner.jpg" alt="ScanServe Banner" width="100%" />
</p>

<p align="center">
  <img src="assets/icon/scanserve_icon_fg.png" alt="ScanServe Emblem" width="84" />
</p>

<h1 align="center">ScanServe</h1>
<p align="center">
  <strong>Table-Side Dining, Live Kitchen Sync & Multi-Cafe Operations</strong><br/>
  Built with Flutter, Riverpod, GoRouter, and Cloud Firestore.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.44-6B1220?style=for-the-badge&logo=flutter&logoColor=FFF8EC" />
  <img src="https://img.shields.io/badge/Firebase-Firestore-C49A3C?style=for-the-badge&logo=firebase&logoColor=2B1A12" />
  <img src="https://img.shields.io/badge/State-Riverpod_3-4A0C16?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Platform-Android-2E6F40?style=for-the-badge&logo=android&logoColor=FFF8EC" />
</p>

---

## Visual Identity

ScanServe is art-directed around a boutique hospitality palette:
- **Primary Burgundy**: `#6B1220` & `#4A0C16`
- **Warm Ivory & Cream**: `#FFF8EC` & `#F7EBD3`
- **Restrained Gold**: `#C49A3C`
- **Typography**: **Fraunces** for editorial headings & **Plus Jakarta Sans** for interface copy

---

## Key Features

### Customer Experience
- **QR Table Scanning**: Scan any table QR (`scanserve://cafe/{cafeId}/table/{tableNumber}`) or jump straight into **Demo Table 5**.
- **Editorial Menu**: Category pills, live search, bestseller filter, veg/non-veg indicators, and `Hero` food-photo transitions.
- **Customizations & Persistent Cart**: Add-ons, special instructions, and local `SharedPreferences` cart persistence (automatically isolated per cafe).
- **UPI Deep-Link & Cash Checkout**: Launch installed UPI apps directly (`upi://pay?...`) with optional transaction ID capture, or pay at the counter.
- **Device-Isolated Live Tracking & Paperless Bills**: Track multiple active orders at your table in real time (filtered by `deviceId` so strangers at the same table never see each other's orders) and download/print **Paperless PDF Bills**.

### Owner & Kitchen Portal
- **Multi-Cafe Sign-Up & Persistent Login**: Register a new cafe with a unique `Cafe ID`, starter categories, and tables—stay logged in across app restarts.
- **Live Order Dashboard**: Real-time order stream with one-tap transitions (`Accept` → `Start Preparing` → `Mark Ready` → `Complete` / `Cancel`), cash payment acceptance, and PDF bill export.
- **Android Lock-Screen & Chime Alerts**: Background/lock-screen Android notifications with a custom two-tone chime (`scanserve_chime.wav`) for new orders, unaccepted orders (> 2 mins), and prep SLAs (> 12 mins).
- **Menu & Photo Upload**: Toggle out-of-stock items, manage categories, and upload dish photos directly from the phone gallery.
- **Sales Analytics**: Revenue, order count, average order value, and top-selling dishes chart (`fl_chart`) with configurable revenue policy.
- **Branded Table QR PDFs**: Generate, preview, and print/download ScanServe-branded table QR stickers individually or all at once.

---

## Demo Credentials
- **Customer**: Tap **Demo Customer** → **Enter Demo Table 5**
- **Owner**: Tap **Owner & Kitchen Portal** → Cafe ID: `maison_roast` • PIN: `1234`

---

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

---

## Setup & Build
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com) and add an Android app (`com.scanserve.scanserve`).
2. Place `google-services.json` in `android/app/google-services.json`.
3. Enable **Cloud Firestore** and **Anonymous Authentication** in Firebase Console, and publish `firestore.rules`.
4. Run:
   ```bash
   flutter pub get
   flutter run
   ```
   To build the Android APK:
   ```bash
   flutter build apk --debug
   ```
