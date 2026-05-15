//
//  PrefixTrie.swift
//  SwiftLesson
//
//  Created by Muhriddinbek Samidov on 19/02/26.
//


final class PrefixTrie<Value> {
    final class Node {
        var value: Value?
        var next: [Character: Node] = [:]
    }
    
    private let root = Node()
    
    func insert(prefix: String, value: Value) {
        var node = root
        for ch in prefix {
            if node.next[ch] == nil { node.next[ch] = Node() }
            node = node.next[ch]!
        }
        node.value = value
    }
    
    func longestMatch(in string: String) -> (value: Value, matchedPrefixLength: Int)? {
        var node = root
        var best: (Value, Int)?
        var i = 0
        
        for ch in string {
            guard let nxt = node.next[ch] else { break }
            i += 1
            node = nxt
            if let v = node.value { best = (v, i) }
        }
        return best.map { ($0.0, $0.1) }
    }
}
