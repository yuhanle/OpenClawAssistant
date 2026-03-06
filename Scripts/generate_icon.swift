#!/usr/bin/env swift

import Foundation
import AppKit

func generateIcon(size: Int, scale: Int = 1, outputPath: String) {
    let actualSize = CGFloat(size * scale)
    let iconSize = NSSize(width: actualSize, height: actualSize)
    
    let image = NSImage(size: iconSize)
    image.lockFocus()
    
    let context = NSGraphicsContext.current!.cgContext
    
    let gradientColors = [
        NSColor(red: 0.18, green: 0.55, blue: 0.97, alpha: 1.0).cgColor,
        NSColor(red: 0.58, green: 0.29, blue: 0.98, alpha: 1.0).cgColor
    ] as CFArray
    
    let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: gradientColors, locations: nil)!
    
    let bounds = CGRect(origin: .zero, size: iconSize)
    let cornerRadius = actualSize * 0.225
    let path = CGPath(roundedRect: bounds, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
    
    context.addPath(path)
    context.clip()
    context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: 0), end: CGPoint(x: actualSize, y: actualSize), options: [])
    
    let centerX = actualSize / 2.0
    let centerY = actualSize / 2.0
    let brainRadius = actualSize * 0.3
    
    let brainColor = NSColor.white.cgColor
    context.setFillColor(brainColor)
    context.setStrokeColor(brainColor)
    context.setLineWidth(actualSize * 0.03)
    
    for i in 0..<6 {
        let angle = Double(i) * Double.pi / 3.0
        let x = centerX + cos(angle) * brainRadius * 0.6
        let y = centerY + sin(angle) * brainRadius * 0.6
        let circlePath = CGPath(ellipseIn: CGRect(x: x - brainRadius * 0.15, y: y - brainRadius * 0.15, width: brainRadius * 0.3, height: brainRadius * 0.3), transform: nil)
        context.addPath(circlePath)
        context.fillPath()
    }
    
    let centerCirclePath = CGPath(ellipseIn: CGRect(x: centerX - brainRadius * 0.25, y: centerY - brainRadius * 0.25, width: brainRadius * 0.5, height: brainRadius * 0.5), transform: nil)
    context.addPath(centerCirclePath)
    context.fillPath()
    
    for i in 0..<6 {
        let angle = Double(i) * Double.pi / 3.0
        let startX = centerX + cos(angle) * brainRadius * 0.25
        let startY = centerY + sin(angle) * brainRadius * 0.25
        let endX = centerX + cos(angle) * brainRadius * 0.45
        let endY = centerY + sin(angle) * brainRadius * 0.45
        
        context.move(to: CGPoint(x: startX, y: startY))
        context.addLine(to: CGPoint(x: endX, y: endY))
        context.strokePath()
    }
    
    image.unlockFocus()
    
    if let tiffData = image.tiffRepresentation,
       let bitmap = NSBitmapImageRep(data: tiffData),
       let pngData = bitmap.representation(using: .png, properties: [:]) {
        try? pngData.write(to: URL(fileURLWithPath: outputPath))
        print("Generated: \(outputPath)")
    }
}

let iconDir = "./WenxiManager/Assets.xcassets/AppIcon.appiconset"

generateIcon(size: 16, scale: 1, outputPath: "\(iconDir)/icon_16x16.png")
generateIcon(size: 16, scale: 2, outputPath: "\(iconDir)/icon_16x16@2x.png")
generateIcon(size: 32, scale: 1, outputPath: "\(iconDir)/icon_32x32.png")
generateIcon(size: 32, scale: 2, outputPath: "\(iconDir)/icon_32x32@2x.png")
generateIcon(size: 128, scale: 1, outputPath: "\(iconDir)/icon_128x128.png")
generateIcon(size: 128, scale: 2, outputPath: "\(iconDir)/icon_128x128@2x.png")
generateIcon(size: 256, scale: 1, outputPath: "\(iconDir)/icon_256x256.png")
generateIcon(size: 256, scale: 2, outputPath: "\(iconDir)/icon_256x256@2x.png")
generateIcon(size: 512, scale: 1, outputPath: "\(iconDir)/icon_512x512.png")
generateIcon(size: 512, scale: 2, outputPath: "\(iconDir)/icon_512x512@2x.png")
generateIcon(size: 1024, scale: 1, outputPath: "\(iconDir)/icon_1024x1024.png")
