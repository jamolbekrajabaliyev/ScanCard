//
//  UCardDetector.swift
//  SwiftLesson
//
//  Created by Muhriddinbek Samidov on 19/02/26.
//


final public class UCardDetector {
    
    typealias BankProc = (bank: UBank, proc: UCardProc)
    
    private let procDetector = UProcDetector()
    
    private let trie = PrefixTrie<BankProc>()
    
    init() {
        let bankPrefixes = UData.bankPrefixes
        for (bank, byProc) in bankPrefixes {
            for (proc, prefixes) in byProc {
                for rawPrefix in prefixes {
                    let p = rawPrefix.digitsOnly
                    guard !p.isEmpty else { continue }
                    trie.insert(prefix: p, value: (bank, proc))
                }
            }
        }
    }
    
    func detect(from scannedPAN: String) -> UCardDetectionResult {
        let pan = scannedPAN.digitsOnly
        guard !pan.isEmpty else {
            return .init(bank: nil, proc: nil, matchedPrefix: nil, cardNumber: scannedPAN)
        }
        
        let procBy4 = procDetector.detect(from: pan)
        
        if let match = trie.longestMatch(in: pan) {
            let (bp, len) = match
            let prefix = String(pan.prefix(len))
            
            let finalProc = bp.proc
            
            return .init(bank: bp.bank, proc: finalProc, matchedPrefix: prefix, cardNumber: scannedPAN)
        }
        
        return .init(bank: nil, proc: procBy4, matchedPrefix: nil, cardNumber: scannedPAN)
    }
    
}
