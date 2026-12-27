import SwiftUI

struct ContentView: View {
    @State private var balance = 25_000
    @State private var reputation = 0
    @State private var listingIndex = 0
    @State private var offer = "10500"
    @State private var owned: [OwnedPhone] = []
    @State private var message = "Добро пожаловать! Найди выгодный вариант и продай его дороже."
    @State private var showingInventory = false

    private var listing: PhoneListing {
        PhoneListing.market[listingIndex % PhoneListing.market.count]
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 18) {
                    HStack(spacing: 12) {
                        statCard(title: "Баланс", value: balance.formatted() + " ₽", color: .green)
                        statCard(title: "Репутация", value: "⭐︎ \(reputation)", color: .orange)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Объявление №\(listingIndex + 1)")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("ПРОДАЖА")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.blue)
                        }
                        ZStack {
                            RoundedRectangle(cornerRadius: 18).fill(Color(.secondarySystemBackground))
                            Image(systemName: "iphone")
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.primary)
                                .padding(28)
                                .frame(height: 150)
                        }
                        .frame(height: 160)

                        Text("\(listing.model) · \(listing.storage)")
                            .font(.title2.bold())
                        Text(listing.details)
                            .foregroundColor(.secondary)
                        HStack {
                            detailPill("АКБ", "\(listing.battery)%")
                            detailPill("Состояние", listing.condition)
                        }
                        HStack {
                            Text("Цена продавца")
                            Spacer()
                            Text(listing.askingPrice.formatted() + " ₽")
                                .font(.title2.bold())
                                .foregroundColor(.green)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Твоё предложение").font(.headline)
                        TextField("Цена в рублях", text: $offer)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                        HStack {
                            actionButton("Предложить", color: .blue) { makeOffer() }
                            actionButton("Купить", color: .green) { buy(at: listing.askingPrice) }
                        }
                        actionButton("Пропустить объявление", color: .gray) { nextListing() }
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 22))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Сообщение").font(.headline)
                        Text(message).foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                    Button {
                        showingInventory = true
                    } label: {
                        Label("Мой склад (\(owned.count))", systemImage: "shippingbox")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Reseller Simulator")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Сброс") { resetGame() }
                }
            }
            .sheet(isPresented: $showingInventory) {
                inventoryView
            }
        }
        .navigationViewStyle(.stack)
    }

    private var inventoryView: some View {
        NavigationView {
            List {
                if owned.isEmpty {
                    Text("Пока нет купленных iPhone. Найди первое выгодное объявление.")
                        .foregroundColor(.secondary)
                }
                ForEach(owned) { phone in
                    VStack(alignment: .leading, spacing: 5) {
                        Text("\(phone.listing.model) · \(phone.listing.storage)").font(.headline)
                        Text("Покупка: \(phone.purchasePrice) ₽")
                            .font(.subheadline).foregroundColor(.secondary)
                        Button("Продать за \(resalePrice(for: phone)) ₽") {
                            sell(phone)
                        }
                        .foregroundColor(.green)
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Мой склад")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { showingInventory = false }
                }
            }
        }
    }

    private func statCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundColor(.secondary)
            Text(value).font(.title3.bold()).foregroundColor(color).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func detailPill(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption2).foregroundColor(.secondary)
            Text(value).font(.subheadline.weight(.semibold))
        }
        .padding(9)
        .background(Color(.tertiarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func actionButton(_ title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.subheadline.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundColor(.white)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    private func makeOffer() {
        guard let amount = Int(offer), amount > 0 else {
            message = "Введи корректную сумму предложения."
            return
        }
        if amount >= listing.askingPrice {
            buy(at: listing.askingPrice)
        } else if amount >= Int(Double(listing.askingPrice) * 0.88) {
            buy(at: amount)
            message = "Продавец согласился на \(amount) ₽. Сделка состоялась!"
        } else {
            let counter = max(amount + 500, Int(Double(listing.askingPrice) * 0.96))
            message = "Продавец: «Слишком мало. Могу уступить до \(counter) ₽»."
        }
    }

    private func buy(at price: Int) {
        guard balance >= price else {
            message = "Недостаточно денег для покупки."
            return
        }
        balance -= price
        owned.append(OwnedPhone(listing: listing, purchasePrice: price))
        reputation += 1
        message = "Покупка завершена: \(listing.model) за \(price) ₽. Теперь телефон на твоём складе."
        nextListing()
    }

    private func resalePrice(for phone: OwnedPhone) -> Int {
        let conditionFactor = phone.listing.battery < 80 ? 1.08 : 1.22
        return Int(Double(phone.purchasePrice) * conditionFactor)
    }

    private func sell(_ phone: OwnedPhone) {
        let price = resalePrice(for: phone)
        balance += price
        owned.removeAll { $0.id == phone.id }
        reputation += 1
        message = "Ты продал \(phone.listing.model) за \(price) ₽. Прибыль: \(price - phone.purchasePrice) ₽."
    }

    private func nextListing() {
        listingIndex = (listingIndex + 1) % PhoneListing.market.count
        offer = String(Int(Double(listing.askingPrice) * 0.9))
    }

    private func resetGame() {
        balance = 25_000
        reputation = 0
        listingIndex = 0
        offer = "10500"
        owned = []
        message = "Новая игра началась. У тебя 25 000 ₽."
    }
}
