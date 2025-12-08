# HowToTax - แอปคำนวณภาษีเงินได้บุคคลธรรมดา

แอปพลิเคชัน Flutter สำหรับคำนวณภาษีเงินได้บุคคลธรรมดา (ประเทศไทย)
ออกแบบมาให้ใช้งานง่าย เหมาะกับทุกวัย

## Features

- คำนวณภาษีแบบ Step-by-Step
- แสดงกราฟขั้นบันไดภาษี
- บันทึกประวัติการคำนวณ
- แจ้งเตือนช่วงยื่นภาษี (ม.ค.-มี.ค.)
- รองรับรายได้หลายประเภท
- ค่าลดหย่อนครบถ้วน

## Tech Stack

- **Framework:** Flutter 3.x
- **State Management:** Provider
- **Local Storage:** Hive
- **Charts:** fl_chart
- **Notifications:** flutter_local_notifications
- **Animations:** flutter_animate

## Getting Started

### Prerequisites

- Flutter SDK >= 3.0.0
- Dart >= 3.0.0
- Android Studio / VS Code
- iOS: Xcode (for iOS development)

### Installation

1. Clone the repository
```bash
git clone https://github.com/your-username/howtotax.git
cd howtotax/howtotax_app
```

2. Install dependencies
```bash
flutter pub get
```

3. Generate Hive adapters (if needed)
```bash
flutter packages pub run build_runner build
```

4. Run the app
```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # Entry point
├── theme/
│   └── app_theme.dart        # Theme & Design System
├── models/
│   ├── tax_bracket.dart      # Tax bracket data
│   └── income_data.dart      # Income model
├── services/
│   ├── tax_calculation_service.dart
│   ├── storage_service.dart
│   └── notification_service.dart
├── providers/
│   └── tax_provider.dart     # State management
├── screens/
│   ├── home_screen.dart
│   ├── calculator_screen.dart
│   ├── result_screen.dart
│   ├── history_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── money_input_field.dart
│   ├── tax_summary_card.dart
│   └── tax_bracket_chart.dart
└── utils/
    └── formatters.dart
```

## Tax Calculation Logic

ใช้ขั้นบันไดภาษีตามกฎหมายไทย (ปีภาษี 2567):

| เงินได้สุทธิ (บาท) | อัตราภาษี |
|-------------------|----------|
| 0 - 150,000 | ยกเว้น |
| 150,001 - 300,000 | 5% |
| 300,001 - 500,000 | 10% |
| 500,001 - 750,000 | 15% |
| 750,001 - 1,000,000 | 20% |
| 1,000,001 - 2,000,000 | 25% |
| 2,000,001 - 5,000,000 | 30% |
| 5,000,001+ | 35% |

## Credits

พัฒนาต่อยอดจากโปรเจค "HOW TO TAX?" โดย [Tae Prasongpongchai](https://taepras.com)

## License

MIT License
