#!/usr/bin/env swift

import Foundation
import AppKit

let originalIconURL = URL(fileURLWithPath: "./new_icon.png")

func generateIcon(size: Int, scale: Int = 1, outputPath: String) {
    let actualSize = size * scale
    let iconSize = NSSize(width: actualSize, height: actualSize)
    
    print("Generating \(outputPath) with size: \(actualSize)x\(actualSize)")
    
    guard let originalImage = NSImage(contentsOf: originalIconURL) else {
        print("Error: Could not load original image from \(originalIconURL.path)")
        return
    }
    
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: actualSize,
        pixelsHigh: actualSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .calibratedRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )
    
    guard let bitmapRep = rep else {
        print("Error: Could not create bitmap representation")
        return
    }
    
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmapRep)
    
    originalImage.draw(in: CGRect(origin: .zero, size: iconSize),
                       from: CGRect(origin: .zero, size: originalImage.size),
                       operation: .copy,
                       fraction: 1.0)
    
    NSGraphicsContext.restoreGraphicsState()
    
    if let pngData = bitmapRep.representation(using: .png, properties: [:]) {
        try? pngData.write(to: URL(fileURLWithPath: outputPath))
        print("Generated: \(outputPath) (\(actualSize)x\(actualSize))")
    }
}

let iconDir = "./WenxiManager/Assets.xcassets/AppIcon.appiconset"

generateIcon(size: 16, scale: 1, outputPath: "\(iconDir)/icon_16x16.png")
generateIcon(size: 16, scale: 2, outputPath: "\(iconDir)/icon_16x16@2x.png")
generateIcon(size: 32, scale: 1, outputPath: "\(iconDir)/icon_32x32.png")
generateIcon(size: 32, scale: 2, outputPath: "\(iconDir)/icon_32x32@2x.png")
generateIcon(size: 64, scale: 1, outputPath: "\(iconDir)/icon_64x64.png")
generateIcon(size: 64, scale: 2, outputPath: "\(iconDir)/icon_64x64@2x.png")
generateIcon(size: 128, scale: 1, outputPath: "\(iconDir)/icon_128x128.png")
generateIcon(size: 128, scale: 2, outputPath: "\(iconDir)/icon_128x128@2x.png")
generateIcon(size: 256, scale: 1, outputPath: "\(iconDir)/icon_256x256.png")
generateIcon(size: 256, scale: 2, outputPath: "\(iconDir)/icon_256x256@2x.png")
generateIcon(size: 512, scale: 1, outputPath: "\(iconDir)/icon_512x512.png")
generateIcon(size: 512, scale: 2, outputPath: "\(iconDir)/icon_512x512@2x.png")
