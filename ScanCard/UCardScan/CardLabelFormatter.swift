//
//  CardLabelFormatter.swift
//  SwiftLesson
//
//  Created by Muhriddinbek Samidov on 19/02/26.
//


struct CardLabelFormatter {
    func makeTitle(bank: UBank?, proc: UCardProc?) -> String {
        switch (bank, proc) {
        case let (.some(b), .some(p)):
            return "\(b.title)'s \(p.title) card"
        case let (.some(b), .none):
            return "\(b.title) card"
        case let (.none, .some(p)):
            return "\(p.title) card"
        default:
            return "Card not detected"
        }
    }
}
