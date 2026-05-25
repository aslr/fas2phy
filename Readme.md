# How to build in Linux

1. Download `Swiftly` by executing:
```
curl -L https://download.swift.org/swiftly/linux/swiftly-$(uname -m).tar.gz > swiftly.tar.gz
tar zxf swiftly.tar.gz
```

2. Finish `Swiftly`installation:
   ```
   ./swiftly init
   ```

3. Check if the right Swift version is installed:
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
7. Alternatively, you can cross-compile a specific architecture on macOS:
   ```
   swift build --swift-sdk aarch64-swift-linux-musl -c release 
   ```
   or
   ```
   swift build --swift-sdk x86_64-swift-linux-musl -c release
   ```
8. Clean the package:
   ```
   swift package clean
   ```
9. Test in the virtual server:
   ```
   multipass shell <ubuntu-shell>
   ```
10. Test the architecture of the executable:
   ```
   file .build/aarch64-swift-linux-musl/release/fas2phy
   ```

