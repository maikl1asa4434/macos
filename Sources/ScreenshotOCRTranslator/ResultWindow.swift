import AppKit
import Foundation

class ResultWindow: NSObject {
    private var window: NSWindow?

    func showResult(original: String, translated: String) {
        // Закрыть предыдущее окно, если оно было открыто
        window?.close()

        // Создать новое окно
        let contentRect = NSRect(x: 0, y: 0, width: 600, height: 400)
        let styleMask: NSWindow.StyleMask = [.titled, .closable, .resizable]

        window = NSWindow(contentRect: contentRect, styleMask: styleMask, backing: .buffered, defer: false)
        window?.title = "Результат перевода"
        window?.center()

        // Создать содержимое
        let contentView = NSView(frame: contentRect)
        contentView.wantsLayer = true
        contentView.layer?.backgroundColor = NSColor.windowBackgroundColor.cgColor

        // Заголовок оригинала
        let originalLabel = NSTextField(labelWithString: "Оригинал (English):")
        originalLabel.font = NSFont.boldSystemFont(ofSize: 13)
        originalLabel.frame = NSRect(x: 20, y: 360, width: 560, height: 20)
        contentView.addSubview(originalLabel)

        // Текст оригинала
        let originalTextView = NSTextView(frame: NSRect(x: 20, y: 220, width: 560, height: 130))
        originalTextView.string = original
        originalTextView.isEditable = false
        originalTextView.isSelectable = true
        originalTextView.font = NSFont.systemFont(ofSize: 12)
        originalTextView.backgroundColor = NSColor.textBackgroundColor
        originalTextView.textColor = NSColor.textColor
        originalTextView.layer?.cornerRadius = 4
        originalTextView.layer?.borderWidth = 1
        originalTextView.layer?.borderColor = NSColor.separatorColor.cgColor

        let originalScrollView = NSScrollView(frame: NSRect(x: 20, y: 220, width: 560, height: 130))
        originalScrollView.documentView = originalTextView
        originalScrollView.hasVerticalScroller = true
        originalScrollView.autohidesScrollers = true
        contentView.addSubview(originalScrollView)

        // Заголовок перевода
        let translatedLabel = NSTextField(labelWithString: "Перевод (Русский):")
        translatedLabel.font = NSFont.boldSystemFont(ofSize: 13)
        translatedLabel.frame = NSRect(x: 20, y: 180, width: 560, height: 20)
        contentView.addSubview(translatedLabel)

        // Текст перевода
        let translatedTextView = NSTextView(frame: NSRect(x: 20, y: 40, width: 560, height: 130))
        translatedTextView.string = translated
        translatedTextView.isEditable = false
        translatedTextView.isSelectable = true
        translatedTextView.font = NSFont.systemFont(ofSize: 12)
        translatedTextView.backgroundColor = NSColor.textBackgroundColor
        translatedTextView.textColor = NSColor.textColor
        translatedTextView.layer?.cornerRadius = 4
        translatedTextView.layer?.borderWidth = 1
        translatedTextView.layer?.borderColor = NSColor.separatorColor.cgColor

        let translatedScrollView = NSScrollView(frame: NSRect(x: 20, y: 40, width: 560, height: 130))
        translatedScrollView.documentView = translatedTextView
        translatedScrollView.hasVerticalScroller = true
        translatedScrollView.autohidesScrollers = true
        contentView.addSubview(translatedScrollView)

        // Кнопка копирования
        let copyButton = NSButton(frame: NSRect(x: 480, y: 10, width: 100, height: 24))
        copyButton.title = "Копировать"
        copyButton.bezelStyle = .rounded
        copyButton.target = self
        copyButton.action = #selector(copyTranslation)
        contentView.addSubview(copyButton)

        window?.contentView = contentView
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    @objc private func copyTranslation() {
        if let window = window,
           let contentView = window.contentView {
            // Найти текст перевода
            for subview in contentView.subviews {
                if let scrollView = subview as? NSScrollView,
                   let textView = scrollView.documentView as? NSTextView,
                   scrollView.frame.origin.y == 40 {
                    let pasteboard = NSPasteboard.general
                    pasteboard.clearContents()
                    pasteboard.setString(textView.string, forType: .string)

                    // Показать уведомление
                    showNotification(message: "Перевод скопирован в буфер обмена")
                    break
                }
            }
        }
    }

    private func showNotification(message: String) {
        let alert = NSAlert()
        alert.messageText = "Успех"
        alert.informativeText = message
        alert.alertStyle = .informational
        alert.addButton(withTitle: "OK")

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            alert.runModal()
        }
    }
}
