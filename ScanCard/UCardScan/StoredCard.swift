//
//  StoredCard.swift
//  ScanCard
//
//  Created by Leon on 5/11/26.
//


import Foundation
  
struct StoredCard: Codable, Equatable {
    var id: UUID
    var bank: String?
    var proccessing: String?
    var cardNumber: String?
    var cardExpire: String?
    var cardHolder: String?
    var scannedAt: Date
    var isFavourite: Bool
 
    init(from result: ScannedCardResult) {
        self.id          = UUID()
        self.bank        = result.bank
        self.proccessing = result.proccessing
        self.cardNumber  = result.cardNumber
        self.cardExpire  = result.cardExpire
        self.cardHolder  = result.cardHolder
        self.scannedAt   = Date()
        self.isFavourite = false
    }
 
    var maskedNumber: String {
        guard let n = cardNumber, n.count == 16 else { return cardNumber ?? "****************" }
        let first6 = n.prefix(6)
        let last4  = n.suffix(4)
        return "\(first6[first6.startIndex..<first6.index(first6.startIndex, offsetBy: 4)]) \(first6[first6.index(first6.startIndex, offsetBy: 4)...])** **** \(last4)"
    }
 
    var displayTitle: String {
        bank ?? proccessing ?? "Unknown card"
    }
 
    var procColor: (r: CGFloat, g: CGFloat, b: CGFloat) {
        switch proccessing?.lowercased() {
        case "uzcard": return (0.12, 0.47, 0.95)
        case "humo":   return (0.95, 0.35, 0.20)
        default:       return (0.50, 0.50, 0.55)
        }
    }
}
  
final class ScanHistoryStore {
 
    static let shared = ScanHistoryStore()
 
    private let key = "com.cardscanner.history.v1"
    private let defaults = UserDefaults.standard
 
    private init() {}
  
    func loadAll() -> [StoredCard] {
        guard let data = defaults.data(forKey: key),
              let cards = try? JSONDecoder().decode([StoredCard].self, from: data)
        else { return [] }
        return cards
    }
  
    func append(_ result: ScannedCardResult) {
        var cards = loadAll()
 
        if let idx = cards.firstIndex(where: { $0.cardNumber == result.cardNumber }) {
            var existing = cards[idx]
            existing.scannedAt = Date()
            if let b = result.bank        { existing.bank        = b }
            if let p = result.proccessing { existing.proccessing = p }
            if let e = result.cardExpire  { existing.cardExpire  = e }
            if let h = result.cardHolder  { existing.cardHolder  = h }
            cards[idx] = existing
        } else {
            cards.insert(StoredCard(from: result), at: 0) 
        }
 
        save(cards)
    }
 
    func toggleFavourite(id: UUID) {
        var cards = loadAll()
        if let idx = cards.firstIndex(where: { $0.id == id }) {
            cards[idx].isFavourite.toggle()
            save(cards)
        }
    }
 
    func delete(id: UUID) {
        var cards = loadAll()
        cards.removeAll { $0.id == id }
        save(cards)
    }
 
    func deleteAll() {
        defaults.removeObject(forKey: key)
    }
 
 
    private func save(_ cards: [StoredCard]) {
        if let data = try? JSONEncoder().encode(cards) {
            defaults.set(data, forKey: key)
        }
    }
}
 
