#!/bin/bash

# 生成圆角应用图标
# 呱呱AI - 青蛙主题

echo "🐸 生成呱呱AI圆角图标..."

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ICONSET_DIR="$PROJECT_DIR/Assets.xcassets/AppIcon.appiconset"

# 创建 Swift 脚本生成带圆角的图标
cat > /tmp/generate_icon_rounded.swift << 'SWIFTEOF'
import Cocoa

func generateIcon(size: Int, outputPath: String) {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    
    let context = NSGraphicsContext.current!.cgContext
    let rect = CGRect(x: 0, y: 0, width: size, height: size)
    
    // 圆角半径 (macOS 图标通常为 22.5%)
    let cornerRadius = CGFloat(size) * 0.225
    
    // 创建圆角路径
    let path = CGPath(roundedRect: rect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
    
    // 裁剪到圆角
    context.addPath(path)
    context.clip()
    
    // 背景 - 绿色渐变 (青蛙主题)
    let colors = [
        NSColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0).cgColor,  // 亮绿色
        NSColor(red: 0.1, green: 0.6, blue: 0.3, alpha: 1.0).cgColor   // 深绿色
    ]
    let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                              colors: colors as CFArray,
                              locations: [0.0, 1.0])!
    context.drawRadialGradient(gradient,
                               startCenter: CGPoint(x: size/2, y: size/2),
                               startRadius: 0,
                               endCenter: CGPoint(x: size/2, y: size/2),
                               endRadius: CGFloat(size)/2,
                               options: .drawsBeforeStartLocation)
    
    // 绘制青蛙 emoji
    let emoji = "🐸"
    let fontSize = CGFloat(size) * 0.55
    let font = NSFont.systemFont(ofSize: fontSize)
    let attributes: [NSAttributedString.Key: Any] = [
        .font: font
    ]
    
    let textSize = emoji.size(withAttributes: attributes)
    let x = (CGFloat(size) - textSize.width) / 2
    let y = (CGFloat(size) - textSize.height) / 2 - CGFloat(size)/25
    let rect2 = NSRect(x: x, y: y, width: textSize.width, height: textSize.height)
    
    emoji.draw(in: rect2, withAttributes: attributes)
    
    // 添加内阴影效果
    context.resetClip()
    context.addPath(path)
    context.setStrokeColor(NSColor.black.withAlphaComponent(0.1).cgColor)
    context.setLineWidth(CGFloat(size) * 0.01)
    context.strokePath()
    
    image.unlockFocus()
    
    // 保存为 PNG
    guard let tiffData = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiffData),
          let pngData = bitmap.representation(using: .png, properties: [:]) else {
        print("Failed to generate icon for size \(size)")
        return
    }
    
    try? pngData.write(to: URL(fileURLWithPath: outputPath))
    print("Generated: \(outputPath)")
}

let sizes = [16, 32, 64, 128, 256, 512, 1024]
let iconsetPath = CommandLine.arguments[1]

for size in sizes {
    let filename = "icon_\(size)x\(size).png"
    generateIcon(size: size, outputPath: "\(iconsetPath)/\(filename)")
    
    if size < 512 {
        let filename2x = "icon_\(size)x\(size)@2x.png"
        generateIcon(size: size * 2, outputPath: "\(iconsetPath)/\(filename2x)")
    }
}

print("✅ 呱呱AI圆角图标生成完成!")
SWIFTEOF

# 运行 Swift 脚本
swift /tmp/generate_icon_rounded.swift "$ICONSET_DIR"

# 更新 Contents.json
cat > "$ICONSET_DIR/Contents.json" << 'JSONEOF'
{
  "images" : [
    {
      "filename" : "icon_16x16.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "16x16"
    },
    {
      "filename" : "icon_16x16@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "16x16"
    },
    {
      "filename" : "icon_32x32.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "32x32"
    },
    {
      "filename" : "icon_32x32@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "32x32"
    },
    {
      "filename" : "icon_128x128.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "128x128"
    },
    {
      "filename" : "icon_128x128@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "128x128"
    },
    {
      "filename" : "icon_256x256.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "256x256"
    },
    {
      "filename" : "icon_256x256@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "256x256"
    },
    {
      "filename" : "icon_512x512.png",
      "idiom" : "mac",
      "scale" : "1x",
      "size" : "512x512"
    },
    {
      "filename" : "icon_512x512@2x.png",
      "idiom" : "mac",
      "scale" : "2x",
      "size" : "512x512"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
JSONEOF

echo "✅ 呱呱AI圆角图标配置完成!"