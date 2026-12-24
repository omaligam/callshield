import Foundation

/// Lista de números bloqueados compartida entre la app y la extensión de CallKit.
enum NumberStore {
    static let appGroup = "group.com.omaligam.callshield"
    private static let key = "blockedNumbers"

    private static var defaults: UserDefaults? {
        UserDefaults(suiteName: appGroup)
    }

    /// Números de desconocidos vistos en Recientes, usados la primera vez.
    private static let seeds: [Int64] = SeedNumbers.all

    static func load() -> [Int64] {
        let saved = (defaults?.array(forKey: key) as? [String] ?? []).compactMap { Int64($0) }
        // Une lo guardado con las semillas para que los números nuevos siempre entren.
        return Array(Set(saved + seeds)).sorted()
    }

    static func save(_ numbers: [Int64]) {
        defaults?.set(numbers.map { String($0) }, forKey: key)
    }

    /// Acepta "55 0000 0000" o "+52 55 0000 0000".
    /// Usa los últimos 10 dígitos. Devuelve el formato internacional sin "+": 52 + 10 dígitos.
    static func normalize(_ input: String) -> Int64? {
        let digits = input.filter { $0.isNumber }
        guard digits.count >= 10 else { return nil }
        let local = digits.suffix(10)
        return Int64("52" + local)
    }

    /// Lee varios números separados por saltos de línea, comas o punto y coma.
    static func parseMany(_ text: String) -> [Int64] {
        text
            .split(whereSeparator: { $0 == "\n" || $0 == "," || $0 == ";" })
            .compactMap { normalize(String($0)) }
    }

    static func display(_ number: Int64) -> String {
        let s = String(number)
        guard s.count == 12 else { return s }
        let local = s.dropFirst(2)
        let a = local.prefix(2)
        let b = local.dropFirst(2).prefix(4)
        let c = local.suffix(4)
        return "+52 \(a) \(b) \(c)"
    }
}
