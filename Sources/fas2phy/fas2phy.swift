// The Swift Programming Language
// https://docs.swift.org/swift-book

import Foundation
import ArgumentParser

@main
struct FasConverter: ParsableCommand {
    nonisolated(unsafe) static var configuration = CommandConfiguration(
        commandName: "fas2phy",
        abstract: "A utility to convert FASTA alignments to PHYLIP or NEXUS formats.",
        version: "2.3.0",
        subcommands: [Phy.self, Nex.self],
        defaultSubcommand: Phy.self
    )
}


