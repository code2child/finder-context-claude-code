import AppKit

func drawIcon(size: Int, outPath: String) {
    let s = CGFloat(size)
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: size,
        pixelsHigh: size,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    )!

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    guard let ctx = NSGraphicsContext.current?.cgContext else { exit(1) }

    // Squircle-like rounded rect background
    let inset = s * 0.06
    let rect = CGRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2)
    let radius = s * 0.22
    let bgPath = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)

    ctx.saveGState()
    ctx.addPath(bgPath)
    ctx.clip()

    let colors = [
        CGColor(red: 0.90, green: 0.49, blue: 0.35, alpha: 1.0), // #E67D59
        CGColor(red: 0.78, green: 0.35, blue: 0.22, alpha: 1.0)  // #C75938
    ] as CFArray
    let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0.0, 1.0])!
    ctx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: s), end: CGPoint(x: s, y: 0), options: [])
    ctx.restoreGState()

    // Subtle inner highlight
    ctx.saveGState()
    ctx.addPath(bgPath)
    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.22))
    ctx.setLineWidth(max(1.0, s * 0.02))
    ctx.strokePath()
    ctx.restoreGState()

    // Center 4-point spark + terminal prompt accent in crisp white
    let cx = s * 0.5
    let cy = s * 0.5
    let rOuter = s * 0.29
    let rInner = s * 0.095

    let spark = CGMutablePath()
    spark.move(to: CGPoint(x: cx, y: cy + rOuter))
    spark.addQuadCurve(to: CGPoint(x: cx + rOuter, y: cy), control: CGPoint(x: cx + rInner, y: cy + rInner))
    spark.addQuadCurve(to: CGPoint(x: cx, y: cy - rOuter), control: CGPoint(x: cx + rInner, y: cy - rInner))
    spark.addQuadCurve(to: CGPoint(x: cx - rOuter, y: cy), control: CGPoint(x: cx - rInner, y: cy - rInner))
    spark.addQuadCurve(to: CGPoint(x: cx, y: cy + rOuter), control: CGPoint(x: cx - rInner, y: cy + rInner))
    spark.closeSubpath()

    ctx.setFillColor(CGColor(red: 1.0, green: 0.98, blue: 0.96, alpha: 0.98))
    ctx.addPath(spark)
    ctx.fillPath()

    NSGraphicsContext.restoreGraphicsState()

    guard let png = rep.representation(using: .png, properties: [:]) else { exit(1) }
    try! png.write(to: URL(fileURLWithPath: outPath))
}

let args = CommandLine.arguments
guard args.count == 2 else {
    fputs("Usage: generate_icon.swift <output_dir>\n", stderr)
    exit(1)
}

let outDir = URL(fileURLWithPath: args[1])
let iconsetDir = outDir.appendingPathComponent("AppIcon.iconset")
try! FileManager.default.createDirectory(at: iconsetDir, withIntermediateDirectories: true)

let specs: [(Int, String)] = [
    (16, "icon_16x16.png"),
    (32, "icon_16x16@2x.png"),
    (32, "icon_32x32.png"),
    (64, "icon_32x32@2x.png"),
    (128, "icon_128x128.png"),
    (256, "icon_128x128@2x.png"),
    (256, "icon_256x256.png"),
    (512, "icon_256x256@2x.png"),
    (512, "icon_512x512.png"),
    (1024, "icon_512x512@2x.png")
]

for (px, name) in specs {
    drawIcon(size: px, outPath: iconsetDir.appendingPathComponent(name).path)
}

drawIcon(size: 16, outPath: outDir.appendingPathComponent("claude-icon.png").path)
drawIcon(size: 32, outPath: outDir.appendingPathComponent("claude-icon@2x.png").path)
