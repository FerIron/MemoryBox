// swift-tools-version: 5.6
import PackageDescription
import AppleProductTypes

let package = Package(
    name: "The Memory Box",
    platforms: [.iOS("16.0")],
    products: [
        .iOSApplication(
            name: "The Memory Box",
            targets: ["AppModule"],
            bundleIdentifier: "com.thememorybox.booth",
            displayVersion: "1.0",
            bundleVersion: "1",
            appIcon: .asset("AppIcon"),
            supportedDeviceFamilies: [.pad],
            supportedInterfaceOrientations: [.landscapeRight, .landscapeLeft, .portrait, .portraitUpsideDown],
            capabilities: [
                .camera(purposeString: "Guests take pictures and videos with the camera."),
                .microphone(purposeString: "Guests record videos and voice messages."),
                .photoLibrary(purposeString: "Pictures and videos guests send are added to the Memory Box album.")
            ],
            additionalInfoPlistContentFilePath: "AppInfo.plist"
        )
    ],
    targets: [
        .executableTarget(name: "AppModule", path: ".", exclude: ["AppInfo.plist"], resources: [.process("Resources")])
    ]
)
