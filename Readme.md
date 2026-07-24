# fas2phy

A utility to convert FASTA alignments to PHYLIP or NEXUS formats.

Usage:

1. Convert a FASTA into a PHYLIP alignment (expected input for PhyML)
   ```
   fas2phy phy <input-path> [-o <output>] [--interleaved]
   ```

2. Convert a FASTA into a sequential NEXUS alignment (expected input for MrBayes)
   ```
   fas2phy nex <input-path> [-o <output>] [--mcmc]
   ```

## How to build for macOS

1. Install swiftly if you do not done so already:

   ```
   brew install swiftly
   swiftly init
   swiftly install --use latest
   ```
2. Update your $PATH by restarting your terminal session or 
   ```
   source <path/to/your/shell/config_file>
   ```

3. Check if the latest Swift version is installed:
   ```
   swift --version
   ```

4. After going to the working directory of the local repository, build a test binary using:
   ```
   swift run fas2phy
   ```

5. To build a final release binary use:
   ```
   swift build -c release
   ```

6. If something goes wrong, you can build a debug binary using just:
    ```
   swift build
   ```

## How to build for Linux and Windows (WSL)

1. Download `Swiftly` by executing:
   ```
   curl -L https://download.swift.org/swiftly/linux/swiftly-$(uname -m).tar.gz > swiftly.tar.gz
   tar zxf swiftly.tar.gz
   ```

2. Finish `Swiftly`installation:
   ```
   ./swiftly init
   ```

3. Check if the latest Swift version is installed:
   ```
   swift --version
   ```
4. Check what SDKs are installed:
   ```
   swift sdk list
   ```
5. Install a specific SDK:
   ```
   swift sdk install https://download.swift.org/swift-6.3.2-release/static-sdk/swift-6.3.2-RELEASE/swift-6.3.2-RELEASE_static-linux-0.1.0.artifactbundle.tar.gz --checksum 3fd798bef6f4408f1ea5a6f94ce4d4052830c4326ab85ebc04f983f01b3da407 
   ```
6. Create a package to build:
```
   mkdir fas2phy
   cd fas2phy
   swift package init --name fas2phy --type executable
   swift run fas2phy
```
1. Alternatively, you can cross-compile a specific architecture on macOS:
   ```
   swift build --swift-sdk aarch64-swift-linux-musl -c release 
   ```
   or
   ```
   swift build --swift-sdk x86_64-swift-linux-musl -c release
   ```
2. Clean the package:
   ```
   swift package clean
   ```
3. Test in the virtual server:
   ```
   multipass shell <ubuntu-shell>
   ```
4.  Test the architecture of the executable:
   ```
   file .build/aarch64-swift-linux-musl/release/fas2phy
   ```

