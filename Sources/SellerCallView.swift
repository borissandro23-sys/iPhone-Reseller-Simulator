import SwiftUI
import AVFoundation
import Speech

private struct CallLine: Identifiable {
    let id = UUID()
    let text: String
    let fromSeller: Bool
}

@MainActor
private final class SellerVoice: ObservableObject {
    @Published var status = "Нажми на микрофон, чтобы ответить"
    @Published var isListening = false
    @Published var recognizedText = ""

    private let synthesizer = AVSpeechSynthesizer()
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "ru-RU"))

    func speak(_ text: String) {
        stopListening()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ru-RU")
        utterance.rate = 0.49
        utterance.pitchMultiplier = 1.0
        status = "Продавец говорит…"
        synthesizer.speak(utterance)
    }

    func startListening(onText: @escaping (String) -> Void) {
        guard !isListening else { return }
        guard recognizer?.isAvailable == true else {
            status = "Распознавание речи сейчас недоступно"
            return
        }

        SFSpeechRecognizer.requestAuthorization { [weak self] authorization in
            DispatchQueue.main.async {
                guard let self else { return }
                guard authorization == .authorized else {
                    self.status = "Разреши распознавание речи в настройках"
                    return
                }
                self.beginRecognition(onText: onText)
            }
        }
    }

    private func beginRecognition(onText: @escaping (String) -> Void) {
        do {
            task?.cancel()
            request = SFSpeechAudioBufferRecognitionRequest()
            guard let request else { return }
            request.shouldReportPartialResults = true

            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowBluetooth])
            try session.setActive(true)

            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            input.removeTap(onBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                request.append(buffer)
            }

            task = recognizer?.recognitionTask(with: request) { [weak self] result, error in
                guard let self else { return }
                if let result {
                    let text = result.bestTranscription.formattedString
                    DispatchQueue.main.async {
                        self.recognizedText = text
                        if result.isFinal {
                            self.stopListening()
                            onText(text)
                        }
                    }
                } else if error != nil {
                    DispatchQueue.main.async {
                        self.stopListening()
                        self.status = "Не удалось распознать речь. Попробуй ещё раз."
                    }
                }
            }

            engine.prepare()
            try engine.start()
            isListening = true
            status = "Слушаю… говори"
        } catch {
            status = "Не удалось включить микрофон"
            stopListening()
        }
    }

    func stopListening() {
        if engine.isRunning { engine.stop() }
        engine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        task = nil
        request = nil
        isListening = false
    }

    func end() {
        stopListening()
        synthesizer.stopSpeaking(at: .immediate)
        try? AVAudioSession.sharedInstance().setActive(false)
        status = "Звонок завершён"
    }
}

struct SellerCallView: View {
    let listing: PhoneListing
    let sellerName: String

    @Environment(\.dismiss) private var dismiss
    @StateObject private var voice = SellerVoice()
    @State private var lines: [CallLine] = []
    @State private var callEnded = false

    private var greeting: String {
        "Алло, здравствуйте! Да, слушаю вас. Вы по поводу \(listing.model)?"
    }

    var body: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 28)

            ZStack {
                Circle().fill(Color.blue.opacity(0.10)).frame(width: 132, height: 132)
                Image(systemName: "person.fill")
                    .font(.system(size: 54))
                    .foregroundColor(.blue)
            }

            VStack(spacing: 6) {
                Text(sellerName).font(.title2.bold())
                Text("\(listing.model) · \(listing.storage)")
                    .font(.subheadline).foregroundColor(.secondary)
                Text(callEnded ? "Звонок завершён" : "Игровой звонок")
                    .font(.caption).foregroundColor(.secondary)
            }

            Text(voice.status)
                .font(.subheadline)
                .foregroundColor(voice.isListening ? .blue : .secondary)
                .multilineTextAlignment(.center)

            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(lines) { line in
                        HStack {
                            if !line.fromSeller { Spacer(minLength: 35) }
                            Text(line.text)
                                .font(.subheadline)
                                .padding(11)
                                .background(line.fromSeller ? Color(.secondarySystemBackground) : Color.blue.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            if line.fromSeller { Spacer(minLength: 35) }
                        }
                    }
                }
                .padding(.horizontal)
            }
            .frame(maxHeight: 190)

            Spacer()

            HStack(spacing: 34) {
                Button {
                    if voice.isListening {
                        voice.stopListening()
                    } else if !callEnded {
                        voice.startListening { text in
                            handleRecognizedSpeech(text)
                        }
                    }
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: voice.isListening ? "mic.fill" : "mic")
                            .font(.system(size: 25))
                            .frame(width: 68, height: 68)
                            .background(voice.isListening ? Color.blue : Color(.secondarySystemBackground))
                            .foregroundColor(voice.isListening ? .white : .primary)
                            .clipShape(Circle())
                        Text(voice.isListening ? "Говорю…" : "Микрофон").font(.caption)
                    }
                }
                .disabled(callEnded)

                Button {
                    finishCall()
                } label: {
                    VStack(spacing: 8) {
                        Image(systemName: "phone.down.fill")
                            .font(.system(size: 24))
                            .frame(width: 68, height: 68)
                            .background(Color.red)
                            .foregroundColor(.white)
                            .clipShape(Circle())
                        Text("Завершить").font(.caption)
                    }
                }
            }
            .padding(.bottom, 28)
        }
        .padding()
        .background(Color(.systemBackground))
        .onAppear {
            lines.append(CallLine(text: greeting, fromSeller: true))
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                voice.speak(greeting)
            }
        }
        .onDisappear { voice.end() }
    }

    private func handleRecognizedSpeech(_ text: String) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty, !callEnded else { return }
        lines.append(CallLine(text: cleaned, fromSeller: false))
        let answer = makeSellerReply(to: cleaned)
        lines.append(CallLine(text: answer, fromSeller: true))
        voice.speak(answer)
    }

    private func makeSellerReply(to text: String) -> String {
        let query = text.lowercased()
        if query.contains("цена") || query.contains("скид") || query.contains("уступ") || query.contains("дешев") {
            return "Небольшой торг возможен. Если заберёте сегодня, могу немного уступить."
        }
        if query.contains("батар") || query.contains("аккум") {
            return "Состояние аккумулятора \(listing.battery) процентов. В объявлении указал честные данные."
        }
        if query.contains("ремонт") || query.contains("разбира") || query.contains("менял") {
            return "Серьёзный ремонт не заявлен. Можете проверить телефон при встрече."
        }
        if query.contains("комплект") || query.contains("короб") || query.contains("заряд") {
            return "По комплекту всё как в описании объявления: \(listing.details)"
        }
        if query.contains("встреч") || query.contains("где") || query.contains("адрес") {
            return "Можем договориться о встрече в людном месте. Время обсудим в сообщениях."
        }
        if query.contains("здрав") || query.contains("алло") {
            return "Да, здравствуйте! Слушаю вас, что хотели узнать?"
        }
        return "Да, телефон ещё продаётся. \(listing.details) Можете предложить свою цену или задать вопрос."
    }

    private func finishCall() {
        callEnded = true
        voice.end()
        dismiss()
    }
}
