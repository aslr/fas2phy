//
//  Common.swift
//  Fas2Phy
//
//  Created by João Varela on 22/07/2026.
//

import Foundation
import ArgumentParser

// MARK: - Shared Logic
struct Common {
    static func loadAndValidate(inputPath: String) throws -> ([(name: String, sequence: String)], Int) {
        let url = URL(fileURLWithPath: inputPath)
        let content = try String(contentsOf: url, encoding: .utf8)
        let entries = parseFasta(content)
        guard let first = entries.first else { throw CleanError("No sequences found.") }
        let len = first.sequence.count
        if entries.contains(where: { $0.sequence.count != len }) {
            throw CleanError("Inconsistent alignment lengths detected.")
        }
        return (entries, len)
    }

    private static func parseFasta(_ content: String) -> [(name: String, sequence: String)] {
        var results: [(name: String, sequence: String)] = []
        let lines = content.components(separatedBy: .newlines)
        var name = "", seqParts: [String] = []
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty { continue }
            if trimmed.hasPrefix(">") {
                if !name.isEmpty { results.append((name, seqParts.joined())) }
                // Use first word of header and clean for MrBayes (no special chars)
                let rawName = String(trimmed.dropFirst()).components(separatedBy: .whitespaces)[0]
                name = rawName.replacingOccurrences(of: "[^a-zA-Z0-9_]", with: "_", options: .regularExpression)
                seqParts = []
            } else {
                seqParts.append(trimmed.replacingOccurrences(of: " ", with: ""))
            }
        }
        if !name.isEmpty { results.append((name, seqParts.joined())) }
        return results
    }

    static func generateSequential(sequences: [(name: String, sequence: String)], length: Int, isNexus: Bool) -> String {
        let maxW = (sequences.map { $0.name.count }.max() ?? 10) + 2
        var out = isNexus ? "" : "\(sequences.count) \(length)\n"
        for (name, seq) in sequences {
            let prefix = isNexus ? "    " : ""
            out += prefix + name.padding(toLength: maxW, withPad: " ", startingAt: 0) + seq + "\n"
        }
        return out
    }

    static func generateInterleaved(sequences: [(name: String, sequence: String)], length: Int, isNexus: Bool) -> String {
        let maxW = (sequences.map { $0.name.count }.max() ?? 10) + 2
        var out = isNexus ? "" : "\(sequences.count) \(length)\n"
        let strideSize = 60
        
        for start in stride(from: 0, to: length, by: strideSize) {
            let end = min(start + strideSize, length)
            for (name, seq) in sequences {
                let startIdx = seq.index(seq.startIndex, offsetBy: start)
                let endIdx = seq.index(seq.startIndex, offsetBy: end)
                let chunk = String(seq[startIdx..<endIdx])
                
                if start == 0 {
                    let prefix = isNexus ? "    " : ""
                    out += prefix + name.padding(toLength: maxW, withPad: " ", startingAt: 0) + chunk + "\n"
                } else {
                    out += String(repeating: " ", count: isNexus ? maxW + 4 : maxW) + chunk + "\n"
                }
            }
            out += "\n"
        }
        return out
    }

    static func write(_ content: String, to path: String?) throws {
        if let path = path {
            try content.write(to: URL(fileURLWithPath: path), atomically: true, encoding: .utf8)
            print("Successfully written to \(path)")
        } else {
            print(content)
        }
    }
}

struct CleanError: LocalizedError {
    var errorDescription: String?
    init(_ desc: String) { self.errorDescription = desc }
}
