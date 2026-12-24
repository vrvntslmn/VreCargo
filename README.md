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
- lib/screens — нийтлэг дээд самбар, нэвтрэх, бүртгүүлэх форм, ачааны жагсаалт, засвар, дэлгэрэнгүй
- lib/providers — хэрэглэгчийн эрх, хүлээлт, алдааны төлөв, дэлгэцийн горим
- lib/data/firebase — Firebase Auth болон Firestore дахь хэрэглэгч, ачаа, трак кодын бүртгэл
- lib/data/local — SQLite хүснэгтүүд, ачаа болон түүхийн хадгалалт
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

Хэрэглэгч өөрийн ачааг нэмж, жагсаалт, нийт төлбөр, төлөвийн түүхийг харна.
Ачааг зөвхөн бүртгүүлсэн үед засах, устгах боломжтой. Трак кодыг том үсэгт
хөрвүүлж tracking цуглуулгад давхардалгүй хадгална. Код солиход ачааны ID,
бүртгэсэн огноо хэвээр үлдэнэ.

Апп эхлээд SQLite дахь тухайн хэрэглэгчийн хуулбарыг харуулж, Firestore-оос
шинэ жагсаалт ирэхэд ачаа, түүхийг нэг transaction дотор шинэчилнэ.
Нэмэх, засах, устгахад интернет хэрэгтэй. Жинлээгүй ачааны үнийг нийтэд оруулахгүй.

Админы дэлгэц, жин ба үнэ тооцох, төлөв урагшлуулах, тэдгээрийн тест,
дэлгэцийн зураг, админы туршилтын мэдээлэл, release APK болон бичлэг үлдсэн.

## Ашигласан материал

Доорх эх файлууд mobile-23B1NUM1351 төслийн shoplite хавтаст бий.

| Эх сурвалж | VreCargo-д хэрхэн ашигласан |
|---|---|
| Лаб 5 — lib/data/local/order_dao.dart | CargoDao-д параметртэй query, transaction, batch ашиглаж ачаа болон түүхийн мөрүүдийг холбосон. |
| Лаб 6 — lib/data/firebase/order_cloud_repository.dart, lib/providers/cloud_orders_provider.dart | Эзний ID-аар Firestore жагсаалтыг сонсож, дэлгэц хаагдахад сонсогчийг зогсооно. |
| ShopLite — lib/screens/orders_screen.dart | Provider-оос төлөв авч жагсаалтаа харуулна. Карго дээр дотоод болон үүлэн өгөгдлийг нэг жагсаалтад харуулдаг. |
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
