import Carbon
import AppKit

class HotKeyManager {
    private var hotKeyRef: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?
    private var callback: (() -> Void)?

    deinit {
        unregisterHotKey()
    }

    func registerHotKey(callback: @escaping () -> Void) {
        self.callback = callback

        // ВАЖНО: Command+Q - это стандартная комбинация для выхода из приложения в macOS
        // Перехват этой комбинации может быть проблематичным
        // Рекомендуется использовать другую комбинацию, например Command+Shift+S

        let keyCode: UInt32 = 12 // 'Q' key
        let modifiers: UInt32 = UInt32(cmdKey) // Command key

        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))

        // Установка обработчика событий
        let handler: EventHandlerUPP = { _, event, userData in
            if let userData = userData {
                let manager = Unmanaged<HotKeyManager>.fromOpaque(userData).takeUnretainedValue()
                manager.callback?()
            }
            return noErr
        }

        InstallEventHandler(GetApplicationEventTarget(), handler, 1, &eventType,
                          UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque()),
                          &eventHandler)

        // Регистрация горячей клавиши
        var hotKeyID = EventHotKeyID(signature: OSType(0x4B4F4B4F), id: 1) // 'KOKO'

        let status = RegisterEventHotKey(keyCode, modifiers, hotKeyID,
                                        GetApplicationEventTarget(), 0, &hotKeyRef)

        if status != noErr {
            print("⚠️  Не удалось зарегистрировать горячую клавишу Command+Q")
            print("ℹ️  Используйте menu bar для запуска функции скриншота")
        } else {
            print("✅ Горячая клавиша Command+Q зарегистрирована")
        }
    }

    func unregisterHotKey() {
        if let hotKeyRef = hotKeyRef {
            UnregisterEventHotKey(hotKeyRef)
            self.hotKeyRef = nil
        }
        if let eventHandler = eventHandler {
            RemoveEventHandler(eventHandler)
            self.eventHandler = nil
        }
    }
}
