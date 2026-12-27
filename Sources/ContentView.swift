import SwiftUI

private struct SellerProfile: Identifiable {
    let id: String
    let name: String
    let subtitle: String
    let preview: String
    let time: String
    let listingIndex: Int
    let initials: String
    let colorIndex: Int
}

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
    @State private var favorites: Set<UUID> = []
    @State private var search = ""
    @State private var category = "Все"
    @State private var sortOrder = "new"
    @State private var tab: MarketTab = .home
    @State private var notice = "Здесь появятся ответы продавцов."
    @State private var showInventory = false
    @State private var selectedChat: SellerProfile?
    @State private var selectedListing: PhoneListing?
    @State private var selectedCallListing: PhoneListing?
    @State private var myListings: [PhoneListing] = []
    @State private var draftModel = ""
    @State private var draftStorage = "128 GB"
    @State private var draftCondition = "Хорошее"
    @State private var draftPrice = ""
    @State private var draftDetails = ""
    @State private var sellNotice = ""

    private let categories = ["Все", "iPhone", "Смартфоны"]
    private let accent = Color(red: 0.02, green: 0.57, blue: 0.91)
    private var listing: PhoneListing { PhoneListing.market[listingIndex % PhoneListing.market.count] }

    private var results: [PhoneListing] {
        let filtered = PhoneListing.market.filter {
            (search.isEmpty || $0.model.localizedCaseInsensitiveContains(search) || $0.details.localizedCaseInsensitiveContains(search))
            && (category == "Все" || category == "iPhone" || category == "Смартфоны")
        }
        if sortOrder == "cheap" { return filtered.sorted { $0.askingPrice < $1.askingPrice } }
        if sortOrder == "expensive" { return filtered.sorted { $0.askingPrice > $1.askingPrice } }
        return filtered
    }
    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch tab {
                case .home: homeView
                case .saved: savedView
                case .sell: sellView
                case .chats:
                    if let seller = selectedChat {
                        LocalAIChatView(listing: PhoneListing.market[seller.listingIndex], sellerName: seller.name) {
                            selectedChat = nil
                        }
                    } else {
                        messagesView
                    }
                case .profile: profileView
                }
            }
            bottomBar
        }
        .background(Color(red: 0.96, green: 0.97, blue: 0.98))
        .sheet(isPresented: $showInventory) { inventoryView }
        .sheet(item: $selectedListing) { item in listingDetailView(item) }
        .sheet(item: $selectedCallListing) { item in SellerCallView(listing: item, sellerName: "Продавец") }
        .preferredColorScheme(.light)
    }

    private var homeView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                header

                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundColor(.secondary)
                    TextField("Поиск по объявлениям", text: $search)
                        .font(.system(size: 16))
                    if !search.isEmpty {
                        Button { search = "" } label: {
                            Image(systemName: "xmark.circle.fill").foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.horizontal, 14).frame(height: 50)
                .background(Color.white).clipShape(RoundedRectangle(cornerRadius: 13))
                .overlay(RoundedRectangle(cornerRadius: 13).stroke(Color.black.opacity(0.06), lineWidth: 1))
                .padding(.horizontal, 16)

                categoryStrip

                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Объявления о продаже").font(.title3.bold())
                        Text("\(results.count) предложений").font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                    Menu {
                        Button("По умолчанию") { sortOrder = "new" }
                        Button("Сначала дешевле") { sortOrder = "cheap" }
                        Button("Сначала дороже") { sortOrder = "expensive" }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "arrow.up.arrow.down")
                            Text(sortOrder == "cheap" ? "Сначала дешевле" : sortOrder == "expensive" ? "Сначала дороже" : "По умолчанию")
                        }.font(.caption.weight(.medium)).foregroundColor(accent)
                    }
                }.padding(.horizontal, 16)

                if results.isEmpty {
                    emptyState("Ничего не найдено", "Попробуй изменить поисковый запрос.")
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(results) { item in listingCard(item) }
                    }
                }

                HStack {
                    Image(systemName: "info.circle")
                    Text("Все объявления и цены созданы для игрового симулятора.")
                }
                .font(.caption2).foregroundColor(.secondary)
                .padding(.horizontal, 16).padding(.bottom, 12)
            }
            .padding(.top, 10)
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 0) {
                    Text("ай").foregroundColor(accent)
                    Text("маркет").foregroundColor(Color(red: 0.13, green: 0.17, blue: 0.22))
                }.font(.system(size: 27, weight: .heavy, design: .rounded))
                Button { } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "mappin.and.ellipse")
                        Text("Город не выбран")
                        Image(systemName: "chevron.down").font(.system(size: 9, weight: .bold))
                    }.font(.caption).foregroundColor(.secondary)
                }
            }
            Spacer()
            Button { tab = .chats } label: {
                Image(systemName: "bubble.left.and.bubble.right")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundColor(Color.primary)
                    .frame(width: 42, height: 42)
                    .background(Color.white).clipShape(Circle())
            }
            Button { tab = .profile } label: {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 22))
                    .foregroundColor(accent)
                    .frame(width: 42, height: 42)
                    .background(Color.white).clipShape(Circle())
            }
        }
        .padding(.horizontal, 16)
    }

    private var categoryStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                ForEach(categories, id: \.self) { item in
                    Button { category = item } label: {
                        Text(item)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 16).padding(.vertical, 10)
                            .foregroundColor(category == item ? .white : Color.primary)
                            .background(category == item ? accent : Color.white)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(category == item ? accent : Color.black.opacity(0.07), lineWidth: 1))
                    }
                }
            }.padding(.horizontal, 16)
        }
    }

    private func listingCard(_ item: PhoneListing) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(LinearGradient(
                        colors: [Color(red: 0.93, green: 0.96, blue: 0.98), Color(red: 0.86, green: 0.91, blue: 0.95)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                VStack(spacing: 5) {
                    Image(systemName: "iphone")
                        .resizable().scaledToFit().frame(height: 92)
                        .foregroundColor(Color(red: 0.25, green: 0.30, blue: 0.36))
                    Text(item.model).font(.caption.weight(.semibold)).foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                Button {
                    if favorites.contains(item.id) { favorites.remove(item.id) }
                    else { favorites.insert(item.id) }
                } label: {
                    Image(systemName: favorites.contains(item.id) ? "heart.fill" : "heart")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(favorites.contains(item.id) ? .red : .primary)
                        .frame(width: 36, height: 36).background(Color.white.opacity(0.96)).clipShape(Circle())
                }.padding(9)
            }
            .frame(height: 178)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 6) {
                Text(item.askingPrice.formatted() + " ₽")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundColor(.primary)
                Text("\(item.model), \(item.storage)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                Text(item.details)
                    .font(.subheadline).foregroundColor(.secondary).lineLimit(2)
                HStack(spacing: 7) {
                    Label("\(item.battery)%", systemImage: "battery.75")
                    Text("·")
                    Text(item.condition)
                }.font(.caption).foregroundColor(.secondary)
                Divider().padding(.top, 2)
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Продавец").font(.caption2).foregroundColor(.secondary)
                        Text("Частное лицо").font(.caption.weight(.medium))
                    }
                    Spacer()
                    Button {
                        let index = PhoneListing.market.firstIndex(where: { $0.id == item.id }) ?? 0
                        selectedChat = SellerProfile(
                            id: "listing-\(index)", name: "Продавец",
                            subtitle: "Продавец · \(item.model)", preview: "Начни переписку",
                            time: "Сейчас", listingIndex: index, initials: "П", colorIndex: 0
                        )
                        tab = .chats
                    } label: {
                        Text("Написать продавцу")
                            .font(.caption.weight(.bold))
                            .foregroundColor(accent)
                            .padding(.horizontal, 13).padding(.vertical, 9)
                            .background(accent.opacity(0.10)).clipShape(Capsule())
                    }
                }
            }.padding(.horizontal, 12).padding(.vertical, 11)
        }
        .padding(9)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.black.opacity(0.045), lineWidth: 1))
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .onTapGesture { selectedListing = item }
        .padding(.horizontal, 16)
    }

    private func listingDetailView(_ item: PhoneListing) -> some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18)
                            .fill(LinearGradient(
                                colors: [Color(red: 0.93, green: 0.96, blue: 0.98), Color(red: 0.84, green: 0.90, blue: 0.95)],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            ))
                        VStack(spacing: 10) {
                            Image(systemName: "iphone")
                                .resizable().scaledToFit().frame(height: 190)
                                .foregroundColor(Color(red: 0.25, green: 0.30, blue: 0.36))
                            Text(item.model).font(.headline).foregroundColor(.secondary)
                        }.padding(24)
                    }
                    .frame(height: 270)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(item.askingPrice.formatted() + " ₽")
                            .font(.system(size: 29, weight: .bold))
                        Text("\(item.model), \(item.storage)")
                            .font(.title3.weight(.semibold))
                        Text("Частное объявление · сегодня")
                            .font(.caption).foregroundColor(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Характеристики").font(.title3.bold())
                        detailRow("Модель", item.model)
                        detailRow("Память", item.storage)
                        detailRow("Состояние", item.condition)
                        detailRow("Ёмкость аккумулятора", "\(item.battery)%")
                        detailRow("Продавец", "Частное лицо")
                    }
                    .padding(15)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Описание").font(.title3.bold())
                        Text(item.details).font(.body).foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(15)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    Button {
                        let index = PhoneListing.market.firstIndex(where: { $0.id == item.id }) ?? 0
                        selectedListing = nil
                        selectedChat = SellerProfile(
                            id: "detail-\(index)", name: "Продавец",
                            subtitle: "Продавец · \(item.model)", preview: "Начни переписку",
                            time: "Сейчас", listingIndex: index, initials: "П", colorIndex: 0
                        )
                        tab = .chats
                    } label: {
                        Label("Написать продавцу", systemImage: "bubble.left")
                            .font(.headline)
                            .frame(maxWidth: .infinity).padding(15)
                            .foregroundColor(.white).background(accent)
                            .clipShape(RoundedRectangle(cornerRadius: 13))
                    }

                    Button {
                        selectedListing = nil
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            selectedCallListing = item
                        }
                    } label: {
                        Label("Позвонить", systemImage: "phone.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity).padding(15)
                            .foregroundColor(accent)
                            .background(accent.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 13))
                    }
                }
                .padding(16)
            }
            .background(Color(red: 0.96, green: 0.97, blue: 0.98))
            .navigationTitle("Объявление")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Готово") { selectedListing = nil }
                }
            }
        }
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).foregroundColor(.secondary)
            Spacer(minLength: 12)
            Text(value).fontWeight(.medium).multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
        .padding(.vertical, 3)
    }

    private var savedView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                pageHeader("Избранное", subtitle: "Объявления, которые ты сохранил")
                let items = PhoneListing.market.filter { favorites.contains($0.id) }
                if items.isEmpty { emptyState("Пока пусто", "Нажимай на сердечко в карточках объявлений.") }
                else { ForEach(items) { listingCard($0) } }
            }.padding(.vertical, 14)
        }
    }


    private var messagesView: some View {
        let sellers = [
            SellerProfile(id: "max", name: "Максим", subtitle: "Продавец · iPhone 11", preview: "Да, объявление актуально.", time: "21:48", listingIndex: 16, initials: "М", colorIndex: 0),
            SellerProfile(id: "anna", name: "Анна", subtitle: "Продавец · iPhone XR", preview: "Могу отправить фото аккумулятора.", time: "Вчера", listingIndex: 13, initials: "А", colorIndex: 1),
            SellerProfile(id: "igor", name: "Игорь", subtitle: "Продавец · iPhone 6s", preview: "За 3 700 ₽ договоримся.", time: "Вчера", listingIndex: 8, initials: "И", colorIndex: 2),
            SellerProfile(id: "dmitry", name: "Дмитрий", subtitle: "Покупатель · iPhone 8", preview: "Телефон ещё в продаже?", time: "Пн", listingIndex: 10, initials: "Д", colorIndex: 3),
            SellerProfile(id: "elena", name: "Елена", subtitle: "Продавец · iPhone 12", preview: "Спасибо, подумаю над предложением.", time: "Вс", listingIndex: 19, initials: "Е", colorIndex: 4)
        ]

        return VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Сообщения").font(.title2.bold())
                    Text("Переписки с продавцами и покупателями")
                        .font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "square.and.pencil")
                    .font(.title3).foregroundColor(accent)
            }
            .padding(.horizontal, 16).padding(.vertical, 14)

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(sellers) { seller in
                        Button {
                            selectedChat = seller
                        } label: {
                            HStack(spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill([Color.blue, Color.pink, Color.orange, Color.green, Color.purple][seller.colorIndex].opacity(0.14))
                                    Text(seller.initials)
                                        .font(.system(size: 21, weight: .semibold))
                                        .foregroundColor([Color.blue, Color.pink, Color.orange, Color.green, Color.purple][seller.colorIndex])
                                }
                                .frame(width: 52, height: 52)

                                VStack(alignment: .leading, spacing: 5) {
                                    HStack {
                                        Text(seller.name).font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Text(seller.time).font(.caption2).foregroundColor(.secondary)
                                    }
                                    Text(seller.subtitle).font(.caption).foregroundColor(accent)
                                    Text(seller.preview).font(.subheadline).foregroundColor(.secondary).lineLimit(1)
                                }
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold)).foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 16).padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Divider().padding(.leading, 80)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .background(Color.white)
    }

    private var sellView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                pageHeader("Продать iPhone", subtitle: "Создай собственное объявление")
                VStack(alignment: .leading, spacing: 13) {
                    Text("Модель iPhone").font(.subheadline.weight(.semibold))
                    TextField("Например, iPhone 12", text: $draftModel)
                        .padding(12).background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    Text("Объём памяти").font(.subheadline.weight(.semibold))
                    Picker("Память", selection: $draftStorage) {
                        ForEach(["16 GB", "32 GB", "64 GB", "128 GB", "256 GB", "512 GB", "1 TB"], id: \.self) { Text($0) }
                    }.pickerStyle(.menu)

                    Text("Состояние").font(.subheadline.weight(.semibold))
                    Picker("Состояние", selection: $draftCondition) {
                        ForEach(["Как новое", "Отличное", "Хорошее", "Удовлетворительное"], id: \.self) { Text($0) }
                    }.pickerStyle(.menu)

                    Text("Цена").font(.subheadline.weight(.semibold))
                    TextField("Сколько хочешь получить, ₽", text: $draftPrice)
                        .keyboardType(.numberPad).padding(12)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    Text("Описание").font(.subheadline.weight(.semibold))
                    TextEditor(text: $draftDetails)
                        .frame(minHeight: 90)
                        .padding(6)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    Button {
                        guard !draftModel.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                              let price = Int(draftPrice), price > 0 else {
                            sellNotice = "Укажи модель iPhone и корректную цену."
                            return
                        }
                        myListings.append(PhoneListing(
                            model: draftModel, storage: draftStorage, battery: 100,
                            condition: draftCondition, askingPrice: price,
                            details: draftDetails.isEmpty ? "Описание не добавлено." : draftDetails
                        ))
                        sellNotice = "Объявление опубликовано в твоём профиле."
                        draftModel = ""
                        draftPrice = ""
                        draftDetails = ""
                    } label: {
                        Text("Опубликовать объявление")
                            .font(.system(size: 16, weight: .bold))
                            .frame(maxWidth: .infinity).padding(14)
                            .background(accent).foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    if !sellNotice.isEmpty {
                        Text(sellNotice).font(.footnote).foregroundColor(.secondary)
                    }
                }
                .padding(16).background(Color.white).clipShape(RoundedRectangle(cornerRadius: 16))

                if !myListings.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Мои объявления").font(.headline)
                        ForEach(myListings) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("\(item.model) · \(item.storage)").font(.subheadline.weight(.semibold))
                                    Text(item.condition).font(.caption).foregroundColor(.secondary)
                                }
                                Spacer()
                                Text("\(item.askingPrice.formatted()) ₽").font(.subheadline.bold())
                            }
                            .padding(12).background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }.padding(16)
        }
    }

    private var profileView: some View {
        ScrollView {
            VStack(spacing: 16) {
                pageHeader("Профиль", subtitle: "Твой игровой аккаунт")
                Image(systemName: "person.crop.circle.fill")
                    .font(.system(size: 68)).foregroundColor(accent)
                Text("Начинающий перекупщик").font(.headline)
                HStack(spacing: 12) {
                    statCard("Баланс", balance.formatted() + " ₽", .green)
                    statCard("Рейтинг", "⭐︎ \(reputation)", .orange)
                }
                Button { showInventory = true } label: {
                    Label("Мои покупки (\(owned.count))", systemImage: "shippingbox")
                        .frame(maxWidth: .infinity).padding(15)
                        .background(Color.white).clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .foregroundColor(.primary)
                Button("Начать заново") { resetGame() }.foregroundColor(.red)
            }.padding(16)
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(MarketTab.allCases, id: \.self) { item in
                Button { tab = item } label: {
                    VStack(spacing: 4) {
                        Image(systemName: item.icon)
                            .font(.system(size: 18, weight: tab == item ? .semibold : .regular))
                        Text(item.rawValue).font(.system(size: 10, weight: tab == item ? .semibold : .medium))
                    }
                    .foregroundColor(tab == item ? accent : .secondary)
                    .frame(maxWidth: .infinity).frame(height: 48)
                    .contentShape(Rectangle())
                    .background {
                        if tab == item {
                            Capsule().fill(Color.white.opacity(0.72))
                                .padding(.horizontal, 3).padding(.vertical, 2)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(Color.white.opacity(0.72), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.12), radius: 16, x: 0, y: 5)
        .padding(.horizontal, 12)
        .padding(.top, 7)
        .padding(.bottom, 6)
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

    private func pageHeader(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.title2.bold())
            Text(subtitle).font(.caption).foregroundColor(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, 16)
    }

    private func emptyState(_ title: String, _ subtitle: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: "magnifyingglass").font(.system(size: 34)).foregroundColor(.secondary)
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
        balance = 25_000
        reputation = 0
        listingIndex = 0
        offer = "10500"
        owned = []
        favorites = []
        notice = "Новая игра началась. Баланс: 25 000 ₽."
    }
}
