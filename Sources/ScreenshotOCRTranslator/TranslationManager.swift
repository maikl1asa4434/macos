import Foundation

class TranslationManager {
    var apiKey: String {
        get {
            return UserDefaults.standard.string(forKey: "GoogleTranslateAPIKey") ?? ""
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "GoogleTranslateAPIKey")
        }
    }

    func translate(_ text: String, from sourceLanguage: String, to targetLanguage: String, completion: @escaping (String?) -> Void) {
        guard !apiKey.isEmpty else {
            print("❌ Google Translate API ключ не установлен")
            print("ℹ️  Откройте настройки в menu bar и введите API ключ")
            completion(nil)
            return
        }

        let baseURL = "https://translation.googleapis.com/language/translate/v2"
        var components = URLComponents(string: baseURL)!

        components.queryItems = [
            URLQueryItem(name: "q", value: text),
            URLQueryItem(name: "source", value: sourceLanguage),
            URLQueryItem(name: "target", value: targetLanguage),
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "format", value: "text")
        ]

        guard let url = components.url else {
            completion(nil)
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Ошибка сети: \(error.localizedDescription)")
                completion(nil)
                return
            }

            guard let data = data else {
                completion(nil)
                return
            }

            do {
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                if let data = json?["data"] as? [String: Any],
                   let translations = data["translations"] as? [[String: Any]],
                   let translation = translations.first?["translatedText"] as? String {
                    completion(translation)
                } else if let error = json?["error"] as? [String: Any],
                          let message = error["message"] as? String {
                    print("❌ API ошибка: \(message)")
                    completion(nil)
                } else {
                    completion(nil)
                }
            } catch {
                print("❌ Ошибка парсинга ответа: \(error.localizedDescription)")
                completion(nil)
            }
        }

        task.resume()
    }
}
