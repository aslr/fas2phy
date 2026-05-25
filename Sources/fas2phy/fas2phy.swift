// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation
import ArgumentParser

@main
struct FasConverter: ParsableCommand {
    nonisolated(unsafe) static var configuration = CommandConfiguration(
        commandName: "fas2phy",
        abstract: "A utility to convert FASTA alignments to PHYLIP or NEXUS formats.",
        version: "2.2.0",
        subcommands: [Phy.self, Nex.self],
        defaultSubcommand: Phy.self
    )
}

// MARK: - PHYLIP Subcommand
struct Phy: ParsableCommand {
    nonisolated(unsafe) static var configuration = CommandConfiguration(
        commandName: "phy",
        abstract: "Convert FASTA to relaxed PHYLIP (Sequential or Interleaved)."
    )

    @Argument(help: "The input FASTA file.")
    var inputPath: String

    @Option(name: .shortAndLong, help: "The output file path.")
    var output: String?

    @Flag(help: "Use interleaved instead of sequential layout.")
    var interleaved = false

    func run() throws {
        let (sequences, length) = try Common.loadAndValidate(inputPath: inputPath)
        let result = interleaved ?
            Common.generateInterleaved(sequences: sequences, length: length, isNexus: false) :
            Common.generateSequential(sequences: sequences, length: length, isNexus: false)
        try Common.write(result, to: output)
    }
}

// MARK: - NEXUS Subcommand
struct Nex: ParsableCommand {
    nonisolated(unsafe) static var configuration = CommandConfiguration(
        commandName: "nex",
        abstract: "Convert FASTA to sequential NEXUS (optimized for MrBayes)."
    )

    @Argument(help: "The input FASTA file.")
    var inputPath: String

    @Option(name: .shortAndLong, help: "The output file path.")
    var output: String?

    @Flag(name: .customLong("mcmc"), help: "Append a MrBayes MCMC block (GTR+I+G, 4 chains).")
    var includeMCMC = false

    func run() throws {
        let (sequences, length) = try Common.loadAndValidate(inputPath: inputPath)
        
        var result = "#NEXUS\n\nBEGIN DATA;\n"
        result += "  DIMENSIONS NTAX=\(sequences.count) NCHAR=\(length);\n"
        // Removed INTERLEAVE from FORMAT line
        result += "  FORMAT DATATYPE=DNA MISSING=? GAP=-;\n"
        result += "  MATRIX\n"
        
        // Force sequential generation for NEXUS
        result += Common.generateSequential(sequences: sequences, length: length, isNexus: true)
        
        result += "  ;\nEND;\n"
        
        if includeMCMC {
            result += """

BEGIN MRBAYES;
    [ Model settings for 18S: GTR + Invariant + Gamma ]
    lset nst=6 rates=invgamma;
    
    [ MCMC settings for 4 threads ]
    mcmcp ngen=1000000 nruns=2 nchains=4 printfreq=1000 samplefreq=500 burninfrac=0.25;
    
    [ Start analysis ]
    mcmc;
    sump;
    sumt;
END;
"""
        }
        
        try Common.write(result, to: output)
    }
}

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

