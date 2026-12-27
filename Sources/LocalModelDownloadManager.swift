import Foundation
import Combine

final class LocalModelDownloadManager: NSObject, ObservableObject, URLSessionDownloadDelegate {
    @Published private(set) var progress: Double = 0
    @Published private(set) var isDownloading = false
    @Published private(set) var isDownloaded = false
    @Published private(set) var errorMessage: String?

    static let modelName = "SmolLM2-360M-Instruct-Q4_K_M.gguf"
    private let modelURL = URL(string: "https://huggingface.co/bartowski/SmolLM2-360M-Instruct-GGUF/resolve/ddde4293f6050e8b81cca2ea2438c2fe444a0d5b/SmolLM2-360M-Instruct-Q4_K_M.gguf")!
    private var session: URLSession?
    private var downloadTask: URLSessionDownloadTask?

    var modelFileURL: URL {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Models", isDirectory: true)
        return directory.appendingPathComponent(Self.modelName)
    }

    override init() {
        super.init()
        isDownloaded = FileManager.default.fileExists(atPath: modelFileURL.path)
    }

    func startDownload() {
        guard !isDownloading, !isDownloaded else { return }
        errorMessage = nil
        progress = 0
        isDownloading = true

        let configuration = URLSessionConfiguration.default
        configuration.allowsCellularAccess = true
        session = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
        downloadTask = session?.downloadTask(with: modelURL)
        downloadTask?.resume()
    }

    func cancelDownload() {
        downloadTask?.cancel()
        downloadTask = nil
        isDownloading = false
        progress = 0
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didWriteData bytesWritten: Int64, totalBytesWritten: Int64,
                    totalBytesExpectedToWrite: Int64) {
        guard totalBytesExpectedToWrite > 0 else { return }
        let value = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
        DispatchQueue.main.async { self.progress = min(max(value, 0), 1) }
    }

    func urlSession(_ session: URLSession, downloadTask: URLSessionDownloadTask,
                    didFinishDownloadingTo location: URL) {
        do {
            if let response = downloadTask.response as? HTTPURLResponse,
               !(200...299).contains(response.statusCode) {
                throw NSError(domain: "ModelDownload", code: response.statusCode,
                              userInfo: [NSLocalizedDescriptionKey: "Сервер вернул ошибку: HTTP \(response.statusCode)"])
            }

            let directory = modelFileURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            if FileManager.default.fileExists(atPath: modelFileURL.path) {
                try FileManager.default.removeItem(at: modelFileURL)
            }
            try FileManager.default.moveItem(at: location, to: modelFileURL)

            DispatchQueue.main.async {
                self.progress = 1
                self.isDownloaded = true
                self.isDownloading = false
                self.downloadTask = nil
                self.session?.invalidateAndCancel()
                self.session = nil
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = error.localizedDescription
                self.isDownloading = false
                self.downloadTask = nil
                self.session?.invalidateAndCancel()
                self.session = nil
            }
        }
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard let error = error else { return }
        DispatchQueue.main.async {
            if (error as NSError).code != NSURLErrorCancelled {
                self.errorMessage = error.localizedDescription
            }
            self.isDownloading = false
            self.downloadTask = nil
            self.session?.invalidateAndCancel()
            self.session = nil
        }
    }
}
