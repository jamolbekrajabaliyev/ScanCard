//
//  UCardDetectionResult.swift
//  SwiftLesson
//
//  Created by Muhriddinbek Samidov on 19/02/26.
//


struct UCardDetectionResult: Equatable {
    let bank: UBank?
    let proc: UCardProc?
    let matchedPrefix: String?
    let cardNumber: String?
    
    func printInfo() {
        print("Card info: \nBank: \(bank?.title ?? "..missing..") \nProccessing: \(proc?.title ?? "..missing..") \nCard number: \(cardNumber ?? "..missing..")")
    }
}

internal extension String {
    var digitsOnly: String { filter(\.isNumber) }
}

