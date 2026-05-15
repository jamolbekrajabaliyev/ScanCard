//
//  CardPANExtractor.swift
//  SwiftLesson
//
//  Created by Muhriddinbek Samidov on 19/02/26.
//


import Foundation

struct CardPANExtractor {
    func extractPAN(from recognizedStrings: [String]) -> String? {
        let candidates = recognizedStrings
            .flatMap { tokenizePossiblePANs(from: $0) }
            .map { $0.filter(\.isNumber) }
            .filter { (12...19).contains($0.count) }
            .sorted { $0.count > $1.count }

        if let luhnOk = candidates.first(where: isValidLuhn(_:)) {
            return luhnOk
        }
        return candidates.first
    }

    private func tokenizePossiblePANs(from text: String) -> [String] {
        let separators = CharacterSet.newlines
            .union(.whitespacesAndNewlines)

        let lines = text.components(separatedBy: separators).filter { !$0.isEmpty }
        return [text] + lines
    }

    func isValidLuhn(_ digits: String) -> Bool {
        let nums = digits.compactMap { $0.wholeNumberValue }
        guard nums.count == digits.count, nums.count >= 12 else { return false }

        var sum = 0
        let parity = nums.count % 2

        for (i, n) in nums.enumerated() {
            var x = n
            if i % 2 == parity {
                x *= 2
                if x > 9 { x -= 9 }
            }
            sum += x
        }
        return sum % 10 == 0
    }
}
