import SwiftUI

private struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let isUser: Bool
}

struct LocalAIChatView: View {
    let listing: PhoneListing
    let sellerName: String
    let onBack: () -> Void

    @State private var draft = ""
    @State private var messages: [ChatMessage] = [
        ChatMessage(text: "Здравствуйте! Интересует телефон?", isUser: false)
    ]
    @StateObject private var modelManager = LocalModelDownloadManager()

    private var scriptedModeNotice: String {
        if modelManager.isDownloaded {
            return "Модель сохранена на устройстве. Для генерации ответов ещё требуется подключить llama.cpp."
        }
        return "Пока используются встроенные ответы. Скачай модель, чтобы подготовить её для офлайн-чата."
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 10) {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.blue)
                            .frame(width: 32, height: 32)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(sellerName).font(.title3.bold())
                        Text("Чат по объявлению").font(.caption).foregroundColor(.secondary)
                    }
                    Spacer()
                }
                Text("\(listing.model) · \(listing.storage) · \(listing.askingPrice.formatted()) ₽")
                    .font(.caption).foregroundColor(.secondary)
                Text(scriptedModeNotice)
                    .font(.caption2).foregroundColor(.orange)
                    .padding(.top, 3)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Локальная ИИ-модель").font(.subheadline.bold())
                            Text("SmolLM2 360M · GGUF · около 271 МБ")
                                .font(.caption2).foregroundColor(.secondary)
                        }
                        Spacer()
                        if modelManager.isDownloaded {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green).font(.title3)
                        }
                    }

                    if modelManager.isDownloading {
                        ProgressView(value: modelManager.progress)
                        HStack {
                            Text("Загрузка модели")
                            Spacer()
                            Text("\(Int(modelManager.progress * 100))%")
                                .monospacedDigit()
                        }.font(.caption).foregroundColor(.secondary)
                    }

                    Button {
                        if modelManager.isDownloading {
                            modelManager.cancelDownload()
                        } else {
                            modelManager.startDownload()
                        }
                    } label: {
                        Label(
                            modelManager.isDownloaded ? "Модель загружена" :
                                (modelManager.isDownloading ? "Отменить загрузку" : "Скачать модель · 271 МБ"),
                            systemImage: modelManager.isDownloaded ? "checkmark" :
                                (modelManager.isDownloading ? "xmark" : "arrow.down.circle")
                        )
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(modelManager.isDownloaded ? Color.green.opacity(0.12) : Color.blue.opacity(0.10))
                        .foregroundColor(modelManager.isDownloaded ? .green : .blue)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .disabled(modelManager.isDownloaded)

                    if let error = modelManager.errorMessage {
                        Text("Ошибка загрузки: \(error)")
                            .font(.caption2).foregroundColor(.red)
                    }
                }
                .padding(11)
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.top, 7)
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
                TextField("Написать продавцу…", text: $draft)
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
