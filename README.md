# Campus Supply — Student Essentials, Simplified

<p align="center">
  <strong>A Flutter &amp; Firebase student essentials e-commerce application with full User Side shopping flows and an Admin Side store workspace.</strong>
</p>

<p align="center">
  <a href="https://jatinkanara21.github.io/Campus_supply/"><strong>Live Web App</strong></a> •
  <a href="#user-side">User Side</a> •
  <a href="#admin-side">Admin Side</a> •
  <a href="#screenshots-user--admin-side">Screenshots</a> •
  <a href="#technology-stack">Tech Stack</a> •
  <a href="#project-structure">Project Structure</a> •
  <a href="./Campus_Supply_Presentation.pptx">Presentation (PPTX)</a>
</p>

---

## Overview

**Campus Supply** brings college stationery, study tech, bags, and everyday campus supplies together in one cross-platform Flutter application backed by **Firebase Authentication**, **Cloud Firestore**, and **Firebase Storage**.

- **Live Web Deployment:** [https://jatinkanara21.github.io/Campus_supply/](https://jatinkanara21.github.io/Campus_supply/)
- **Project Presentation:** [`./Campus_Supply_Presentation.pptx`](./Campus_Supply_Presentation.pptx)
- **Firebase Setup Guide:** [`./FIREBASE_SETUP.md`](./FIREBASE_SETUP.md)

---

## User Side

- **Onboarding & Authentication (`#/splash`, `#/login`, `#/register`):** Branded splash screen, Firebase email/password sign-in, password reset, and new student account registration.
- **Home & Discovery (`#/home`):** Featured hero banners, global search bar, quick category tiles, *Popular this week* highlights, and curated *Student bundles*.
- **Shop & Category Filtering (`#/shop`):** Searchable product catalog with category chips (`Bags`, `Electronics`, `Essentials`, `Stationery`, `Study Essentials`).
- **Product Details (`#/product`):** Product overview, ratings, INR (`₹`) pricing, stock availability, quantity stepper, *Add to cart*, and *Add to wishlist*.
- **Student Bundles (`#/bundles`):** Ready-made student kits (`Campus Daily Kit`, `Exam Ready Kit`, `Study Setup Kit`) with included-item details and package pricing.
- **Wishlist & Cart (`#/wishlist`, `#/cart`):** Save favourite products, move saved items to the cart, adjust item quantities, and view real-time line totals and subtotals.
- **Checkout, Payment System & Order Tracking (`#/checkout`, `DemoPaymentScreen`, `#/orders`):** Delivery address form with **UPI · Demo**, **Card · Demo**, and **Cash on Delivery** options; dedicated payment screen (`DemoPaymentScreen`) with UPI ID / 16-digit card validation, simulated zero-charge safety notices, idempotency key protection, and atomic Firestore order + stock transactions; order history with expandable item/bundle breakdowns, payment status/transaction IDs, and 4-stage progress (`Pending` → `Confirmed` → `Shipped` → `Delivered`).
- **Profile & Information Pages (`#/profile`, `#/about`, `#/faq`, `#/contact`):** Account overview, brand story, expandable FAQ accordion, and store support details.

---

## Admin Side

- **Admin Dashboard (`#/admin`):** Store KPI overview (`Products`, `Orders`, `Users`, `Modules`), storefront banner management, catalog seeding/demo utilities, and quick-access shortcuts.
- **Product Management:** Search, filter by category, add, edit, and delete products with stock quantities and images.
- **Category Management:** Create, search, and update product categories.
- **Bundle Management:** Build and edit student bundles by selecting included products and defining package prices.
- **Order Management:** Filter orders by status (`All`, `Pending`, `Confirmed`, `Shipped`, `Delivered`, `Cancelled`), inspect customer delivery details, and update fulfillment status.
- **User Management:** View registered accounts, search by email, and filter/manage roles (`Admin` / `User`).

---

## Technology Stack

| Layer | Packages / Services |
| :--- | :--- |
| **Framework & Language** | Flutter (`uses-material-design: true`), Dart SDK `^3.12.2` |
| **Firebase Services** | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, Cloud Functions (`functions/`) |
| **UI & Media** | `google_fonts`, `cupertino_icons`, `flutter_svg`, `image_picker`, `flutter_scene`, `vector_math` |
| **Utilities & Storage** | `shared_preferences`, `http`, `path` |
| **Deployment** | GitHub Pages (`.github/workflows/flutter-web.yml`), `firebase.json` |

---

## Project Structure

```text
lib/
├── database/
│   ├── firestore_database.dart
│   ├── firestore_seed.dart
│   └── local_demo_orders.dart
├── screens/
│   ├── about_screen.dart
│   ├── admin_management_screen.dart
│   ├── admin_screen.dart
│   ├── bundles_screen.dart
│   ├── cart_screen.dart
│   ├── checkout_screen.dart
│   ├── contact_screen.dart
│   ├── demo_payment_screen.dart
│   ├── faq_screen.dart
│   ├── home_screen.dart
│   ├── login_screen.dart
│   ├── orders_screen.dart
│   ├── product_detail_screen.dart
│   ├── profile_screen.dart
│   ├── register_screen.dart
│   ├── shop_screen.dart
│   ├── splash_screen.dart
│   └── wishlist_screen.dart
├── services/
│   ├── auth_service.dart
│   ├── github_image_upload_service.dart
│   └── image_storage_service.dart
├── theme/
│   └── app_theme.dart
├── widgets/
│   ├── app_image.dart
│   ├── campus_logo.dart
│   └── customer_bottom_nav.dart
├── firebase_options.dart
└── main.dart

screenshots/        # Local application screenshots (User Side & Admin Side)
functions/          # Firebase Cloud Functions
firestore-tests/    # Firestore security rules tests
```

---

## Screenshots (User & Admin Side)

> All screenshots are stored locally in [`./screenshots/`](./screenshots/) using local relative paths.

### User Side

#### 1. Onboarding & Authentication

| Splash Screen | Login Screen | Register Screen |
| :---: | :---: | :---: |
| ![Splash Screen](./screenshots/01_splash.png) | ![Login Screen](./screenshots/02_login.png) | ![Register Screen](./screenshots/03_register.png) |

#### 2. Storefront & Discovery

| Home Screen | Shop & Categories | Product Details |
| :---: | :---: | :---: |
| ![Home Screen](./screenshots/04_home.png) | ![Shop & Categories](./screenshots/05_shop_categories.png) | ![Product Details](./screenshots/06_product_details.png) |

| Student Bundles | Wishlist |
| :---: | :---: |
| ![Student Bundles](./screenshots/07_student_bundles.png) | ![Wishlist](./screenshots/08_wishlist.png) |

#### 3. Cart, Checkout, Payment System & Order Tracking

| Cart | Checkout | Payment System (UPI / Card Demo) |
| :---: | :---: | :---: |
| ![Cart](./screenshots/09_cart.png) | ![Checkout](./screenshots/10_checkout.png) | ![Payment System](./screenshots/11_payment.png) |

| Payment Confirmation | My Orders — History | My Orders — Full Details |
| :---: | :---: | :---: |
| ![Payment Confirmation](./screenshots/12_payment_success.png) | ![My Orders History](./screenshots/13_orders_history.png) | ![My Orders Full Details](./screenshots/14_orders_details.png) |

#### 4. Profile & Information Pages

| Profile | About Campus Supply |
| :---: | :---: |
| ![Profile](./screenshots/15_profile.png) | ![About Campus Supply](./screenshots/16_about.png) |

| FAQ | Contact |
| :---: | :---: |
| ![FAQ](./screenshots/17_faq.png) | ![Contact](./screenshots/18_contact.png) |

---

### Admin Side

| Admin Dashboard | Product Management |
| :---: | :---: |
| ![Admin Dashboard](./screenshots/19_admin_dashboard.png) | ![Product Management](./screenshots/20_admin_products.png) |

| Category Management | Bundle Management |
| :---: | :---: |
| ![Category Management](./screenshots/21_admin_categories.png) | ![Bundle Management](./screenshots/22_admin_bundles.png) |

| Order Management | User Management |
| :---: | :---: |
| ![Order Management](./screenshots/23_admin_orders.png) | ![User Management](./screenshots/24_admin_users.png) |

---

## Running Locally

1. Ensure Flutter (`^3.12.2` Dart SDK) is installed and configured.
2. Follow [`./FIREBASE_SETUP.md`](./FIREBASE_SETUP.md) if setting up your own Firebase project (do not commit private service-account secrets).
3. Install dependencies and run:

```bash
flutter pub get
flutter run -d chrome
```

To create a production web build:

```bash
flutter build web --release
```

---

## Project Team

**LJ University — Flutter Project (Group 2)**  
**Faculty Guide:** Urvika Shah

| Name | ID |
| :--- | :--- |
| Jatin Kanara | F10 |
| Jaydeep Rathod | D51 |
| Krish Sabalpara | D51 |
