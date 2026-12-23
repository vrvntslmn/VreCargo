# VreCargo

Гадаадаас ирэх ачааны бүртгэл, хяналтын Flutter апп. Android дээр ажиллана.

Оюутны код 23B1NUM1351. Тариф 2500 + 100 × 1 = 2600 ₮/кг, доод үнэ 3000 ₮.

## Ажиллуулах

Flutter SDK, Android SDK болон Android төхөөрөмж эсвэл эмулятор бэлдэнэ.
Firebase төсөлд Email/Password идэвхтэй, Firestore дүрэм тавигдсан байх шаардлагатай.

    flutter pub get
    flutter run

## Бүтэц

- lib/main.dart — Firebase, SQLite, тохиргоо болон нэвтрэлтийг эхлүүлнэ
- lib/app.dart — MultiProvider, горим, router-ийг холбоно
- lib/screens — нийтлэг дээд самбар, нэвтрэх, бүртгүүлэх форм
- lib/providers — хэрэглэгчийн эрх, хүлээлт, алдааны төлөв, дэлгэцийн горим
- lib/data/firebase — Firebase Auth болон Firestore дахь хэрэглэгчийн бүртгэл
- lib/data/local — SQLite хүснэгтүүд
- lib/models — ачаа, төлөв
- lib/core — замын хамгаалалт, өнгө, оролтын шалгалт
- test — нэгж болон дэлгэцийн тест

Утасны дугаарыг Firebase Auth-д зориулж дотоод имэйл хэлбэрт оруулна.
SMS баталгаажуулалт байхгүй. Нууц үгийг SQLite эсвэл Firestore-д бичихгүй.
Шинэ бүртгэл зөвхөн user эрхтэй. Админы эрхийг апп дотроос өөрчлөх боломжгүй.

## Шалгах

    flutter analyze
    flutter test
    flutter build apk --debug

## Явц

Эхний хувилбарт хоёр эрхийн нүүр дэлгэц түр гарчигтай.
Ачааны үйлдлүүд, өгөгдлийн синк, үнэ ба төлөвийн тест, дэлгэцийн зураг,
туршилтын админы мэдээлэл, release APK болон бичлэг үлдсэн.

## Ашигласан материал

Доорх эх файлууд mobile-23B1NUM1351 төслийн shoplite хавтаст бий.

| Эх сурвалж | VreCargo-д хэрхэн ашигласан |
|---|---|
| ShopLite — lib/main.dart, lib/app.dart | Апп эхлүүлэх кодыг салгаж, MultiProvider болон Consumer ашиглан төлөв, горимыг холбосон. |
| ShopLite — lib/core/theme.dart, lib/screens/home_shell.dart | AppTheme.light(), AppTheme.dark() болон дэлгэцүүдийн нийтлэг Scaffold бүтцийг дээд самбарт тохируулсан. |
| Лаб 5 — lib/providers/settings_provider.dart | SharedPreferences дотор theme_mode түлхүүрээр горим хадгалж сэргээнэ. Өмнөх dark утгыг мөн уншина. |
| Лаб 5 — lib/core/router.dart | Нэвтрэлт өөрчлөгдөхөд redirect дахин ажиллана. Каргод хэрэглэгч, админы замыг эрхээр ялгасан. |
| Лаб 5 — lib/data/local/app_database.dart | SQLite нээхдээ өгөгдлийн сангийн factory, замыг тестэд солих боломжтой болгосон. Ачааны гурван хүснэгтийг даалгаварт зориулж зохиосон. |
| ShopLite — lib/models/order_status.dart | Төлөвийн enum болон монгол тайлбарыг тусдаа cargo_status.dart файлд байрлуулсан. |
| ShopLite — lib/core/validators.dart, lib/widgets/cloud_auth_form.dart | Нэр, утас, нууц үгийн шалгалтыг формоос салгаж, controller-уудыг dispose хийдэг. |
| Лаб 6 — lib/data/firebase/cloud_auth_repository.dart, lib/providers/cloud_auth_provider.dart | Firebase үйлдэл, алдааны тайлбарыг Repository-д, ачаалал болон эрхийн төлөвийг Provider-д хариуцуулсан. |
| Лаб 5, 6 — test/lab5_test.dart, test/lab6_test.dart | test/lab_patterns_test.dart дотор sqflite_common_ffi ашиглан санах ойд SQLite шалгаж, firebase_auth_mocks болон fake_cloud_firestore ашиглан бодит бүртгэлд нөлөөлөхгүйгээр тестэлсэн. Эдгээр тест Firestore Security Rules-ийг шалгахгүй. |

Codex-ийг шаардлага задлах, Flutter код боловсруулах, лабораторийн кодтой харьцуулах,
Firebase тохируулах, тест бичих, алдаа засах, баримтжуулахад ашигласан.
AI-аар гаргасан загварыг дизайны санаа авахад ашигласан.
