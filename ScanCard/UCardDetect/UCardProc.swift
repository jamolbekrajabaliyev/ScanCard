//
//  UCardProc.swift
//  SwiftLesson
//
//  Created by Muhriddinbek Samidov on 19/02/26.
//


enum UCardProc: String, CaseIterable {
    case uzcard
    case humo
    
    var title: String {
        switch self {
        case .uzcard: return "Uzcard"
        case .humo:   return "HUMO"
        }
    }
}

struct UProcDetector {
    private let map: [String: UCardProc] = [
        "8600": .uzcard,
        "5614": .uzcard,
        "9860": .humo
    ]
    
    func detect(from pan: String) -> UCardProc? {
        let s = pan.digitsOnly
        guard s.count >= 4 else { return nil }
        return map[String(s.prefix(4))]
    }
}
