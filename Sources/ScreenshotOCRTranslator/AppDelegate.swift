import AppKit
import Foundation

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var hotKeyManager: HotKeyManager?
    var screenshotManager: ScreenshotManager?
    var ocrManager: OCRManager?
    var translationManager: TranslationManager?
    var resultWindow: ResultWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Настройка приложения в menu bar
        setupMenuBar()

        // Инициализация менеджеров
        screenshotManager = ScreenshotManager()
        ocrManager = OCRManager()
        translationManager = TranslationManager()
        resultWindow = ResultWindow()

        // Настройка горячих клавиш
        setupHotKeys()

        print("📸 Screenshot OCR Translator запущен!")
        print("⌨️  Нажмите Command+Q для создания скриншота")
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "doc.text.viewfinder", accessibilityDescription: "Screenshot OCR")
            button.image?.isTemplate = true
        }

        let menu = NSMenu()

        menu.addItem(NSMenuItem(title: "Сделать скриншот (⌘Q)", action: #selector(triggerScreenshot), keyEquivalent: ""))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Настройки...", action: #selector(openSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Выход", action: #selector(quitApp), keyEquivalent: "q"))

        statusItem?.menu = menu
    }

    private func setupHotKeys() {
        hotKeyManager = HotKeyManager()
        hotKeyManager?.registerHotKey { [weak self] in
            self?.triggerScreenshot()
        }
    }

    @objc func triggerScreenshot() {
        print("🔄 Запуск процесса скриншот -> OCR -> перевод...")

        // 1. Сделать скриншот области
        screenshotManager?.captureScreenRegion { [weak self] imageURL in
            guard let self = self, let imageURL = imageURL else {
                print("❌ Ошибка: не удалось создать скриншот")
                return
            }

            print("✅ Скриншот создан: \(imageURL.path)")

            // 2. Распознать текст
            self.ocrManager?.recognizeText(from: imageURL) { recognizedText in
                guard let text = recognizedText, !text.isEmpty else {
                    print("❌ Ошибка: текст не распознан")
                    self.showError("Текст не обнаружен на скриншоте")
                    return
                }

                print("✅ Текст распознан: \(text)")

                // 3. Перевести текст
                self.translationManager?.translate(text, from: "en", to: "ru") { translatedText in
                    guard let translation = translatedText else {
                        print("❌ Ошибка: не удалось перевести текст")
                        self.showError("Ошибка перевода")
                        return
                    }

                    print("✅ Перевод получен: \(translation)")

                    // 4. Показать результат
                    DispatchQueue.main.async {
                        self.resultWindow?.showResult(original: text, translated: translation)
                    }
                }
            }
        }
    }

    @objc func openSettings() {
        let alert = NSAlert()
        alert.messageText = "Настройки"
        alert.informativeText = "Введите ваш Google Cloud API ключ для переводов:"
        alert.alertStyle = .informational

        let inputTextField = NSTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
        inputTextField.stringValue = translationManager?.apiKey ?? ""
        alert.accessoryView = inputTextField

        alert.addButton(withTitle: "Сохранить")
        alert.addButton(withTitle: "Отмена")

        if alert.runModal() == .alertFirstButtonReturn {
            translationManager?.apiKey = inputTextField.stringValue
            UserDefaults.standard.set(inputTextField.stringValue, forKey: "GoogleTranslateAPIKey")
            print("✅ API ключ сохранен")
        }
    }

    @objc func quitApp() {
        NSApplication.shared.terminate(nil)
    }

    private func showError(_ message: String) {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "Ошибка"
            alert.informativeText = message
            alert.alertStyle = .warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }
}
