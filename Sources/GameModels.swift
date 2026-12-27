import Foundation

struct PhoneListing: Identifiable {
    let id = UUID()
    let model: String
    let storage: String
    let battery: Int
    let condition: String
    let askingPrice: Int
    let details: String

    static let market: [PhoneListing] = [
        .init(model: "iPhone XR", storage: "128 GB", battery: 86, condition: "Хорошее", askingPrice: 11_500, details: "Face ID работает, есть небольшие царапины."),
        .init(model: "iPhone 11", storage: "64 GB", battery: 78, condition: "Удовлетворительное", askingPrice: 14_000, details: "Работает исправно, аккумулятор заметно изношен."),
        .init(model: "iPhone 8", storage: "64 GB", battery: 91, condition: "Хорошее", askingPrice: 7_000, details: "Аккуратный корпус, Touch ID работает."),
        .init(model: "iPhone 12", storage: "128 GB", battery: 84, condition: "Хорошее", askingPrice: 22_000, details: "Без серьёзных дефектов, полный сброс выполнен."),
        .init(model: "iPhone SE (2020)", storage: "128 GB", battery: 88, condition: "Хорошее", askingPrice: 8_500, details: "Компактная модель, Touch ID работает.")
    ]
}

struct OwnedPhone: Identifiable {
    let id = UUID()
    let listing: PhoneListing
    let purchasePrice: Int
}
