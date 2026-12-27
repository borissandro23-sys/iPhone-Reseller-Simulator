import SwiftUI

private struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
}

struct LocalAIChatView: View {
    let listing: PhoneListing

    @State private var draft = ""
    @State private var messages: [ChatMessage] = [
        ChatMessage(text: "Здравствуйте! Интересует телефон?", isUser: false)
    ]

    private var scriptedModeNotice: String {
        "Демо-режим: пока используются встроенные ответы. Локальная GGUF-модель ещё не подключена."
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Чат с продавцом").font(.title2.bold())
                Text("\(listing.model) · \(listing.storage) · \(listing.askingPrice.formatted()) ₽")
                    .font(.caption).foregroundColor(.secondary)
                Text(scriptedModeNotice)
                    .font(.caption2).foregroundColor(.orange)
                    .padding(.top, 3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()

            Divider()

            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(messages) { message in
                        HStack {
                            if message.isUser { Spacer(minLength: 45) }
                            Text(message.text)
                                .font(.body)
                                .padding(11)
                                .foregroundColor(message.isUser ? .white : .primary)
                                .background(message.isUser ? Color.blue : Color(.secondarySystemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 15))
                            if !message.isUser { Spacer(minLength: 45) }
                        }
                    }
                }
                .padding()
            }

            HStack(spacing: 8) {
                TextField("Написать продавцу…", text: $draft, axis: .vertical)
                    .lineLimit(1...4)
                    .padding(10)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                Button(action: send) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : .blue)
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding()
        }
        .background(Color(.systemBackground))
    }

    private func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        messages.append(ChatMessage(text: text, isUser: true))
        draft = ""

        let answer: String
        let normalized = text.lowercased()
        if normalized.contains("цена") || normalized.contains("уступ") || normalized.contains("скид") || normalized.contains("за ") {
            answer = "Могу немного уступить. Предложите вашу цену, обсудим."
        } else if normalized.contains("батар") || normalized.contains("аккум") {
            answer = "Состояние аккумулятора указано в объявлении: \(listing.battery)%."
        } else if normalized.contains("face id") || normalized.contains("дефект") || normalized.contains("царап") {
            answer = listing.details + " Можете задать дополнительные вопросы."
        } else if normalized.contains("актуал") || normalized.contains("здрав") {
            answer = "Да, объявление актуально. Телефон пока не продан."
        } else {
            answer = "Спасибо за сообщение! Телефон \(listing.model) ещё продаётся. Что именно хотите уточнить?"
        }
        messages.append(ChatMessage(text: answer, isUser: false))
    }
}
