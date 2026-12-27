import Foundation

struct PhoneListing: Identifiable {
    let id = UUID()
    let model: String
    let storage: String
    let battery: Int
    let condition: String
    let askingPrice: Int
    let details: String

    /// Игровые цены в рублях. Это стартовые цены объявлений, а не гарантированная рыночная оценка.
    static let market: [PhoneListing] = [
        .init(model: "iPhone 2G", storage: "8 GB", battery: 72, condition: "Удовлетворительное", askingPrice: 9_000, details: "Редкая первая модель. Есть потёртости, комплект неполный."),
        .init(model: "iPhone 3G", storage: "8 GB", battery: 75, condition: "Удовлетворительное", askingPrice: 2_500, details: "Есть следы использования, экран без крупных трещин."),
        .init(model: "iPhone 3GS", storage: "16 GB", battery: 79, condition: "Хорошее", askingPrice: 3_500, details: "Всё работает, задняя крышка с царапинами."),
        .init(model: "iPhone 4", storage: "16 GB", battery: 81, condition: "Хорошее", askingPrice: 2_800, details: "Компактный корпус, есть небольшие потёртости."),
        .init(model: "iPhone 4s", storage: "16 GB", battery: 76, condition: "Удовлетворительное", askingPrice: 2_400, details: "Работает, аккумулятор держит заряд недолго."),
        .init(model: "iPhone 5", storage: "16 GB", battery: 74, condition: "Удовлетворительное", askingPrice: 2_200, details: "На корпусе заметны следы использования."),
        .init(model: "iPhone 5s", storage: "16 GB", battery: 83, condition: "Хорошее", askingPrice: 3_000, details: "Touch ID работает, есть мелкие царапины."),
        .init(model: "iPhone 6", storage: "32 GB", battery: 80, condition: "Хорошее", askingPrice: 3_500, details: "Экран целый, корпус немного потёрт."),
        .init(model: "iPhone 6s", storage: "32 GB", battery: 82, condition: "Хорошее", askingPrice: 4_000, details: "Touch ID работает, все основные функции проверены."),
        .init(model: "iPhone 7", storage: "32 GB", battery: 78, condition: "Удовлетворительное", askingPrice: 4_000, details: "Есть царапины на корпусе, аккумулятор изношен."),
        .init(model: "iPhone 8", storage: "64 GB", battery: 91, condition: "Хорошее", askingPrice: 5_500, details: "Аккуратный корпус, Touch ID работает."),
        .init(model: "iPhone 8", storage: "256 GB", battery: 84, condition: "Хорошее", askingPrice: 6_500, details: "Памяти много, на рамке есть небольшие потёртости."),
        .init(model: "iPhone X", storage: "64 GB", battery: 80, condition: "Удовлетворительное", askingPrice: 7_000, details: "Face ID работает нестабильно, есть царапины на рамке."),
        .init(model: "iPhone XR", storage: "64 GB", battery: 88, condition: "Хорошее", askingPrice: 9_000, details: "Face ID работает, экран без трещин."),
        .init(model: "iPhone XR", storage: "128 GB", battery: 86, condition: "Хорошее", askingPrice: 10_000, details: "Face ID работает, есть небольшие царапины."),
        .init(model: "iPhone XS", storage: "64 GB", battery: 79, condition: "Удовлетворительное", askingPrice: 8_500, details: "OLED-экран исправен, аккумулятор заметно изношен."),
        .init(model: "iPhone 11", storage: "64 GB", battery: 84, condition: "Хорошее", askingPrice: 12_000, details: "Работает исправно, на корпусе пара мелких царапин."),
        .init(model: "iPhone 11", storage: "128 GB", battery: 78, condition: "Удовлетворительное", askingPrice: 11_000, details: "Есть следы использования, аккумулятор изношен."),
        .init(model: "iPhone SE (2020)", storage: "128 GB", battery: 88, condition: "Хорошее", askingPrice: 8_000, details: "Компактная модель, Touch ID работает."),
        .init(model: "iPhone 12", storage: "64 GB", battery: 82, condition: "Хорошее", askingPrice: 14_000, details: "Face ID работает, корпус с небольшими потёртостями."),
        .init(model: "iPhone 12", storage: "128 GB", battery: 90, condition: "Отличное", askingPrice: 17_000, details: "Аккуратное состояние, комплектная коробка."),
        .init(model: "iPhone 13", storage: "128 GB", battery: 87, condition: "Хорошее", askingPrice: 21_000, details: "Без серьёзных дефектов, Face ID работает."),
        .init(model: "iPhone 14", storage: "128 GB", battery: 91, condition: "Отличное", askingPrice: 27_000, details: "Хорошее состояние, все функции проверены."),
        .init(model: "iPhone 15", storage: "128 GB", battery: 89, condition: "Хорошее", askingPrice: 34_000, details: "Есть мелкие следы использования, ремонт не заявлен."),
        .init(model: "iPhone 16", storage: "128 GB", battery: 96, condition: "Отличное", askingPrice: 48_000, details: "Почти без следов использования, полный комплект."),
        .init(model: "iPhone 17", storage: "256 GB", battery: 98, condition: "Отличное", askingPrice: 62_000, details: "Почти новый телефон, продавец готов показать чек."),
        .init(model: "iPhone 18", storage: "256 GB", battery: 100, condition: "Отличное", askingPrice: 79_000, details: "Игровое объявление для новой модели. Состояние близко к идеальному.")
    ]
}

struct OwnedPhone: Identifiable {
    let id = UUID()
    let listing: PhoneListing
    let purchasePrice: Int
}
