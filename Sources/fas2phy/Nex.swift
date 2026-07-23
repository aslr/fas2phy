//
//  Nex.swift
//  Fas2Phy
//
//  Created by João Varela on 22/07/2026.
//

import Foundation
import ArgumentParser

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

    @Flag(name: .customLong("mcmc"), help: "Append a MrBayes MCMC block (GTR+I+G, 4 chains); if ommited, a model averaging MCMC block will be added instead.")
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
            result += NexBlock.gtrIGamma
        } else {
            result += NexBlock.default
        }
        
        try Common.write(result, to: output)
    }
}

struct NexBlock {
    // model GTR+I+G - usually a good starting point for 18S sequences
    static let gtrIGamma = """
    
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
    
    // model averaging - samples across different models during the MCMC run
    static let `default` = """
    
        BEGIN MRBAYES;
            [ Reversible-jump MCMC over substitution models ]
            lset nst=mixed rates=invgamma;
            
            [ MCMC settings for 4 threads ]
            mcmcp ngen=1000000 nruns=2 nchains=4 samplefreq=500 burninfrac=0.25;
    
            [ Start analysis ]
            mcmc;
            sump;
            sumt;
        END;
    """
}
