import SwiftUI

private enum MarketTab: String, CaseIterable {
    case home = "Главная", saved = "Избранное", sell = "Продать", chats = "Сообщения", profile = "Профиль"
    var icon: String {
        switch self {
        case .home: return "house"
        case .saved: return "heart"
        case .sell: return "plus.circle"
        case .chats: return "bubble.left.and.bubble.right"
        case .profile: return "person"
        }
    }
}

struct ContentView: View {
    @State private var balance = 25_000
    @State private var reputation = 0
    @State private var listingIndex = 0
    @State private var offer = "10500"
    @State private var owned: [OwnedPhone] = []
    @State private var favorites: Set<String> = []
    @State private var search = ""
    @State private var tab: MarketTab = .home
    @State private var notice = "Здесь появятся ответы продавцов."
    @State private var showInventory = false

    private var listing: PhoneListing { PhoneListing.market[listingIndex % PhoneListing.market.count] }
    private var results: [PhoneListing] {
        PhoneListing.market.filter { search.isEmpty || $0.model.localizedCaseInsensitiveContains(search) }
    }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case .home: homeView
                case .saved: savedView
                case .sell: sellView
                case .chats: chatsView
                case .profile: profileView
                }
            }
            bottomBar
        }
        .background(Color(.systemGroupedBackground))
        .sheet(isPresented: $showInventory) { inventoryView }
        .preferredColorScheme(.light)
    }

    private var homeView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Объявления рядом").font(.title2.bold())
                        Text("Покупай и продавай технику").font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: "location.fill").foregroundColor(.blue)
                    Text("Мой город").font(.caption.weight(.medium))
                }.padding(.horizontal)

                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Поиск по объявлениям", text: $search)
                }
                .padding(13).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 9) {
                        ForEach(["Все", "iPhone", "Смартфоны", "Аксессуары"], id: \.self) { item in
                            Text(item).font(.subheadline.weight(.medium))
                                .padding(.horizontal, 15).padding(.vertical, 9)
                                .background(item == "Все" ? Color.blue : Color.white)
                                .foregroundColor(item == "Все" ? .white : .primary)
                                .clipShape(Capsule())
                        }
                    }.padding(.horizontal)
                }

                Text("Свежие объявления").font(.headline).padding(.horizontal)
                if results.isEmpty {
                    emptyState("Ничего не найдено", "Попробуй изменить поисковый запрос.")
                } else {
                    ForEach(results) { item in listingCard(item) }
                }
            }.padding(.vertical, 14)
        }
    }

    private func listingCard(_ item: PhoneListing) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 12).fill(Color(red: 0.94, green: 0.95, blue: 0.97))
                Image(systemName: "iphone").resizable().scaledToFit()
                    .foregroundColor(Color(red: 0.28, green: 0.32, blue: 0.38))
                    .padding(32).frame(height: 155)
                Button {
                    if favorites.contains(item.model) { favorites.remove(item.model) }
                    else { favorites.insert(item.model) }
                } label: {
                    Image(systemName: favorites.contains(item.model) ? "heart.fill" : "heart")
                        .foregroundColor(favorites.contains(item.model) ? .red : .primary)
                        .padding(10).background(Color.white).clipShape(Circle())
                }.padding(9)
            }.frame(height: 155)

            VStack(alignment: .leading, spacing: 6) {
                Text(item.askingPrice.formatted() + " ₽").font(.title3.bold())
                Text("\(item.model), \(item.storage)").font(.body.weight(.medium))
                Text(item.details).font(.caption).foregroundColor(.secondary).lineLimit(2)
                Text("Аккумулятор \(item.battery)% · \(item.condition)")
                    .font(.caption2).foregroundColor(.secondary)
                HStack {
                    Text("Сегодня · Игровое объявление").font(.caption2).foregroundColor(.secondary)
                    Spacer()
                    Button("Предложить") {
                        listingIndex = PhoneListing.market.firstIndex(where: { $0.id == item.id }) ?? 0
                        offer = String(Int(Double(item.askingPrice) * 0.9))
                        tab = .sell
                    }.font(.caption.bold()).foregroundColor(.blue)
                }
            }.padding(12)
        }
        .padding(8).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var savedView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Избранное").font(.title2.bold()).padding(.horizontal)
                let items = PhoneListing.market.filter { favorites.contains($0.model) }
                if items.isEmpty { emptyState("Пока пусто", "Нажимай на сердечко в объявлениях.") }
                else { ForEach(items) { listingCard($0) } }
            }.padding(.vertical)
        }
    }

    private var sellView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Предложение продавцу").font(.title2.bold())
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Image(systemName: "iphone").font(.system(size: 42))
                            .frame(width: 76, height: 88).background(Color(.secondarySystemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        VStack(alignment: .leading, spacing: 5) {
                            Text("\(listing.model) · \(listing.storage)").font(.headline)
                            Text("Состояние: \(listing.condition)").font(.caption).foregroundColor(.secondary)
                            Text("Цена: \(listing.askingPrice.formatted()) ₽").font(.subheadline.bold())
                        }
                    }
                    Divider()
                    Text("Твоя цена").font(.headline)
                    TextField("Сумма в рублях", text: $offer).keyboardType(.numberPad)
                        .padding(12).background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    Button("Отправить предложение") { makeOffer() }
                        .fontWeight(.bold).frame(maxWidth: .infinity).padding(14)
                        .background(Color.blue).foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    Button("Купить за \(listing.askingPrice.formatted()) ₽") { buy(listing.askingPrice) }
                        .frame(maxWidth: .infinity).padding(10).foregroundColor(.blue)
                }.padding().background(Color.white).clipShape(RoundedRectangle(cornerRadius: 16))
                Text(notice).font(.subheadline).foregroundColor(.secondary).padding()
                Button("Следующее объявление") { nextListing() }.frame(maxWidth: .infinity)
            }.padding()
        }
    }

    private var chatsView: some View {
        VStack(spacing: 12) {
            Text("Сообщения").font(.title2.bold())
            emptyState("Пока нет сообщений", "Переписка с продавцами появится здесь.")
            Spacer()
        }.padding()
    }

    private var profileView: some View {
        ScrollView {
            VStack(spacing: 16) {
                Image(systemName: "person.crop.circle.fill").font(.system(size: 66)).foregroundColor(.blue)
                Text("Мой профиль").font(.title2.bold())
                Text("Начинающий продавец").foregroundColor(.secondary)
                HStack {
                    statCard("Баланс", balance.formatted() + " ₽", .green)
                    statCard("Рейтинг", "⭐︎ \(reputation)", .orange)
                }
                Button { showInventory = true } label: {
                    Label("Мои покупки (\(owned.count))", systemImage: "shippingbox")
                        .frame(maxWidth: .infinity).padding().background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                Button("Начать заново") { resetGame() }.foregroundColor(.red)
            }.padding()
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(MarketTab.allCases, id: \.self) { item in
                Button { tab = item } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon).font(.system(size: 19))
                        Text(item.rawValue).font(.system(size: 10, weight: .medium))
                    }
                    .foregroundColor(tab == item ? .blue : .secondary)
                    .frame(maxWidth: .infinity).padding(.vertical, 9)
                }
            }
        }.background(Color.white)
        .overlay(alignment: .top) { Rectangle().fill(Color.black.opacity(0.08)).frame(height: 0.5) }
    }

    private var inventoryView: some View {
        NavigationView {
            List {
                if owned.isEmpty { Text("Пока нет купленных iPhone.") }
                ForEach(owned) { phone in
                    VStack(alignment: .leading, spacing: 6) {
                        Text("\(phone.listing.model) · \(phone.listing.storage)").font(.headline)
                        Text("Покупка: \(phone.purchasePrice) ₽").font(.caption).foregroundColor(.secondary)
                        Button("Продать за \(resalePrice(phone)) ₽") { sell(phone) }.foregroundColor(.green)
                    }.padding(.vertical, 4)
                }
            }
            .navigationTitle("Мои покупки")
            .toolbar { ToolbarItem(placement: .navigationBarTrailing) { Button("Готово") { showInventory = false } } }
        }
    }

    private func emptyState(_ title: String, _ subtitle: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "tray").font(.system(size: 34)).foregroundColor(.secondary)
            Text(title).font(.headline)
            Text(subtitle).font(.caption).foregroundColor(.secondary).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity).padding(28)
    }

    private func statCard(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundColor(.secondary)
            Text(value).font(.title3.bold()).foregroundColor(color).minimumScaleFactor(0.7)
        }.frame(maxWidth: .infinity, alignment: .leading).padding()
            .background(Color.white).clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func makeOffer() {
        guard let amount = Int(offer), amount > 0 else { notice = "Введи корректную сумму."; return }
        if amount >= listing.askingPrice { buy(listing.askingPrice) }
        else if amount >= Int(Double(listing.askingPrice) * 0.88) {
            buy(amount); notice = "Продавец согласился на \(amount) ₽!"
        } else {
            let counter = max(amount + 500, Int(Double(listing.askingPrice) * 0.96))
            notice = "Продавец: «Могу уступить до \(counter) ₽»."
        }
    }

    private func buy(_ price: Int) {
        guard balance >= price else { notice = "Недостаточно денег."; return }
        balance -= price
        owned.append(OwnedPhone(listing: listing, purchasePrice: price))
        reputation += 1
        notice = "Покупка завершена: \(listing.model) за \(price) ₽."
        nextListing()
    }

    private func resalePrice(_ phone: OwnedPhone) -> Int {
        Int(Double(phone.purchasePrice) * (phone.listing.battery < 80 ? 1.08 : 1.22))
    }

    private func sell(_ phone: OwnedPhone) {
        let price = resalePrice(phone)
        balance += price
        owned.removeAll { $0.id == phone.id }
        reputation += 1
        notice = "Продано за \(price) ₽. Прибыль: \(price - phone.purchasePrice) ₽."
    }

    private func nextListing() {
        listingIndex = (listingIndex + 1) % PhoneListing.market.count
        offer = String(Int(Double(listing.askingPrice) * 0.9))
    }

    private func resetGame() {
        balance = 25_000; reputation = 0; listingIndex = 0
        offer = "10500"; owned = []; favorites = []
        notice = "Новая игра началась. Баланс: 25 000 ₽."
    }
}
