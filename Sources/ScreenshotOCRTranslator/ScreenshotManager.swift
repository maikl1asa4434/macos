import AppKit
import Foundation

class ScreenshotManager {
    func captureScreenRegion(completion: @escaping (URL?) -> Void) {
        // Создаем временный файл для скриншота
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = "screenshot_\(Date().timeIntervalSince1970).png"
        let fileURL = tempDir.appendingPathComponent(fileName)

        // Используем утилиту screencapture для интерактивного выбора области
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
        task.arguments = [
            "-i",           // Интерактивный режим
            "-s",           // Только выделенная область
            "-o",           // Не включать тень окна
            fileURL.path    // Путь к файлу
        ]

        task.terminationHandler = { process in
            DispatchQueue.main.async {
                if process.terminationStatus == 0 && FileManager.default.fileExists(atPath: fileURL.path) {
                    completion(fileURL)
                } else {
                    completion(nil)
                }
            }
        }

        do {
            try task.run()
        } catch {
            print("❌ Ошибка запуска screencapture: \(error)")
            completion(nil)
        }
    }
}
