// swift-tools-version: 6.0
// The swift-tools-version declares the minimum version of Swift required to build this package.
//--------------------------------------------------------------------------------------------------

import PackageDescription

//--------------------------------------------------------------------------------------------------

let package = Package (
  name: "TextEditorWithLineNumbers",
  platforms: [.macOS (.v14)],
  products: [
    .library (name: "TextEditorWithLineNumbers", targets: ["TextEditorWithLineNumbers"])
  ],
  targets: [
    .target (name: "TextEditorWithLineNumbers")
  ]
)

//--------------------------------------------------------------------------------------------------
