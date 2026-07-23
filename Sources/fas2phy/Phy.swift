//
//  Phy.swift
//  Fas2Phy
//
//  Created by João Varela on 22/07/2026.
//

import Foundation
import ArgumentParser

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
