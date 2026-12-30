// Lays rendered example pictures side by side for the README.
// Run after rendering both example configs: swift tools/make-docs.swift
import AppKit

func sheet(_ files: [String], height: CGFloat, to path: String) {
    let reps = files.map { NSBitmapImageRep(data: try! Data(contentsOf: URL(fileURLWithPath: $0)))! }
    let widths = reps.map { height * CGFloat($0.pixelsWide) / CGFloat($0.pixelsHigh) }
    let gap: CGFloat = 36
    let size = NSSize(width: widths.reduce(gap) { $0 + $1 + gap }, height: height + 2 * gap)
    let out = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width), pixelsHigh: Int(size.height), bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: out)
    NSGraphicsContext.current!.imageInterpolation = .high
    var x = gap
    for (rep, width) in zip(reps, widths) {
        let frame = NSRect(x: x, y: gap, width: width, height: height)
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(roundedRect: frame, xRadius: 26, yRadius: 26).addClip()
        rep.draw(in: frame)
        NSGraphicsContext.restoreGraphicsState()
        x += width + gap
    }
    try! out.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}

let portrait = "example/out"
sheet(["\(portrait)/en/iphone-6.9/01-today.png", "\(portrait)/de/iphone-6.9/02-progress.png",
       "\(portrait)/en/iphone-6.9/03-together.png", "\(portrait)/de/ipad-13/01-today.png"], height: 860, to: "docs/example.png")
let wide = "example/out-more/en/iphone-6.9-landscape"
sheet(["\(wide)/01-beside.png", "\(wide)/02-three.png"], height: 430, to: "docs/landscape.png")
