.PHONY: build run clean install xcode help

help:
	@echo "Screenshot OCR Translator - Makefile команды:"
	@echo ""
	@echo "  make build    - Собрать проект (release)"
	@echo "  make run      - Собрать и запустить"
	@echo "  make clean    - Очистить build файлы"
	@echo "  make xcode    - Сгенерировать Xcode проект"
	@echo "  make install  - Установить в /Applications"
	@echo ""

build:
	@echo "🔨 Сборка проекта..."
	swift build -c release

run: build
	@echo "🚀 Запуск приложения..."
	.build/release/ScreenshotOCRTranslator

clean:
	@echo "🧹 Очистка build файлов..."
	swift package clean
	rm -rf .build
	rm -rf *.xcodeproj
	rm -rf *.xcworkspace

xcode:
	@echo "📱 Генерация Xcode проекта..."
	swift package generate-xcodeproj
	@echo "✅ Откройте ScreenshotOCRTranslator.xcodeproj в Xcode"

install: build
	@echo "📦 Установка в /Applications..."
	@echo "⚠️  Требуется создать .app bundle для установки"
	@echo "   Используйте Xcode для создания .app файла"
