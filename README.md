# Sales Representative Management - نظام إدارة المناديب 🚀

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)

A professional mobile application built with **Flutter** to streamline sales operations, track customer visits, and manage product catalogs with full offline support.

تطبيق احترافي متكامل مخصص لإدارة عمليات المبيعات، تتبع زيارات المناديب، وإدارة كتالوج المنتجات مع دعم كامل للعمل بدون إنترنت.

---

## 📸 Screenshots | لقطات من التطبيق

### 🏠 Main Experience | التجربة الرئيسية
| Main Screen | Product List | Brands | Categories |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/mainscreen.jpg" width="200" /> | <img src="screenshots/products.jpg" width="200" /> | <img src="screenshots/brands.jpg" width="200" /> | <img src="screenshots/categories.jpg" width="200" /> |

### 🛒 Sales & Orders | المبيعات والطلبات
| Cart System | Sent Orders | Order Details | Refresh & Sync |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/cart.jpg" width="200" /> | <img src="screenshots/sentorder.jpg" width="200" /> | <img src="screenshots/oderdetails.jpg" width="200" /> | <img src="screenshots/refreshdata.jpg" width="200" /> |

### 📍 Visits & Customers | الزيارات والعملاء
| Add Visit | Add Customer | Location Tracking | Filters |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/addvisit.jpg" width="200" /> | <img src="screenshots/addnewcustomer.jpg" width="200" /> | <img src="screenshots/location.jpg" width="200" /> | <img src="screenshots/filtersheet.jpg" width="200" /> |

---

## 🌟 Key Features | المميزات الرئيسية

*   **Offline-First Implementation:** Complete local storage support using `Hive` for seamless work without internet.
*   **دعم العمل بدون إنترنت:** تخزين محلي كامل للبيانات باستخدام Hive لضمان استمرارية العمل في كل الظروف.
*   **Advanced State Management:** Robust logic handling using `Cubit/BLoC`.
*   **إدارة حالة متقدمة:** معالجة منطق العمل بكفاءة عالية باستخدام Cubit/BLoC.
*   **Clean Architecture:** Strictly followed (Data, Domain, Presentation layers) for scalability.
*   **هيكلية نظيفة:** اتباع معايير Clean Architecture لضمان سهولة الصيانة والتطوير المستقبلي.
*   **Optimized Data Sync:** Background synchronization for products, brands, and categories.
*   **مزامنة البيانات:** مزامنة ذكية للمنتجات، العلامات التجارية، والفئات في الخلفية.

---

## 🛠 Tech Stack | التقنيات المستخدمة

*   **Framework:** Flutter & Dart.
*   **State Management:** BLoC / Cubit.
*   **Networking:** Dio with custom Interceptors & Repositories.
*   **Local Database:** Hive (NoSQL).
*   **Dependency Injection:** Get_it.
*   **Architecture:** Clean Architecture (Feature-driven).

---

## 📥 Installation & Setup | التحميل والتشغيل

### 📱 Download APK
يمكنك تحميل نسخة الـ APK وتجربتها مباشرة من قسم الـ **Releases** في هذا المستودع.
You can download the APK directly from the **Releases** section.

---

### ⚙️ How to Run Locally | كيفية التشغيل

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Leen-alkayyali/sales_rep2.git
   cd sales_rep2
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase (Optional):**
   - Copy `android/app/google-services.json.example` to `android/app/google-services.json` and add your Firebase credentials if needed.

4. **Run the app:**
   ```bash
   flutter run
   ```

---

## 📞 Contact | التواصل

Developed by **Leen AL-kayyali**
*   **LinkedIn:** [linkedin.com/in/leen-alkayyali](https://www.linkedin.com/in/leen-alkayyali)
*   **Email:** leenalkayyali25@gmail.com

---

### 🛡 License | الترخيص
This repository is a **Showcase Version**. Sensitive business logic and private API endpoints have been removed to protect company data.
هذا المستودع مخصص للعرض فقط. تم إخفاء منطق العمل الحساس وروابط الـ API الخاصة لحماية بيانات الشركة.
