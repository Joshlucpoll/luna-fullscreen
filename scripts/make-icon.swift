// Draws the 1024px app icon: Luna-style mark in the middle, fullscreen corner brackets around it.
// Run: swift scripts/make-icon.swift LunaFullscreen/Assets.xcassets/AppIcon.appiconset/AppIcon.png
import CoreGraphics
import CoreImage
import Foundation
import ImageIO
import UniformTypeIdentifiers

let size = 1024.0
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.png"
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: Int(size), height: Int(size), bitsPerComponent: 8, bytesPerRow: 0,
                    space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)! // icons must be opaque
// Flip so y grows downwards, matching the reference artwork coordinates.
ctx.translateBy(x: 0, y: size); ctx.scaleBy(x: 1, y: -1)

func rgb(_ hex: UInt32) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
}

// Background: Luna purple diagonal gradient.
let gradient = CGGradient(colorsSpace: space, colors: [rgb(0x9A4DFF), rgb(0x7426F2)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size, y: size), options: [])

let white = rgb(0xFFFFFF)

// Fullscreen brackets: one L per corner, inside the iOS corner mask.
let inset = 190.0, arm = 150.0
ctx.setStrokeColor(white); ctx.setLineWidth(52); ctx.setLineCap(.round); ctx.setLineJoin(.round)
for (cx, cy, dx, dy) in [(inset, inset, 1.0, 1.0), (size - inset, inset, -1.0, 1.0),
                         (inset, size - inset, 1.0, -1.0), (size - inset, size - inset, -1.0, -1.0)] {
    ctx.move(to: CGPoint(x: cx, y: cy + dy * arm))
    // Round the bend instead of a sharp 90° corner.
    ctx.addArc(tangent1End: CGPoint(x: cx, y: cy), tangent2End: CGPoint(x: cx + dx * arm, y: cy), radius: 120)
    ctx.addLine(to: CGPoint(x: cx + dx * arm, y: cy))
}
ctx.strokePath()

// Luna mark, traced from the 512px favicon (centred at 256) and scaled into the middle.
let scale = 1.6
func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: size / 2 + (x - 256) * scale, y: size / 2 + (y - 256) * scale) }

let outer = [p(251, 168), p(163, 325), p(348, 345)]
let blobs: [(CGPoint, Double)] = [(outer[0], 46), (outer[1], 36), (outer[2], 38)]
// Hole vertices pulled toward the centre; the rounded stroke below grows it back out.
let holeRaw = [(240.0, 226.0), (197.0, 316.0), (298.0, 309.0)]
let (hx, hy) = (holeRaw.map(\.0).reduce(0, +) / 3, holeRaw.map(\.1).reduce(0, +) / 3)
let hole = holeRaw.map { p(hx + ($0.0 - hx) * 0.8, hy + ($0.1 - hy) * 0.8) }

// Draw the mark on its own layer so it can be smoothed before compositing.
let mark = CGContext(data: nil, width: Int(size), height: Int(size), bitsPerComponent: 8, bytesPerRow: 0,
                     space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
mark.translateBy(x: 0, y: size); mark.scaleBy(x: 1, y: -1)
mark.setFillColor(white); mark.setStrokeColor(white)
mark.addLines(between: outer); mark.closePath()
mark.setLineWidth(46 * scale); mark.setLineJoin(.round)
mark.drawPath(using: .fillStroke)
for (c, r) in blobs { mark.fillEllipse(in: CGRect(x: c.x - r * scale, y: c.y - r * scale, width: 2 * r * scale, height: 2 * r * scale)) }
// Punch the triangular hole (rounded corners) through to transparent.
mark.setBlendMode(.clear)
mark.addLines(between: hole); mark.closePath()
mark.setLineWidth(26 * scale)
mark.drawPath(using: .fillStroke)

// Blur then threshold the alpha: turns the sharp blob/arm joins into smooth fillets, like the real logo.
let raw = CIImage(cgImage: mark.makeImage()!)
let smooth = raw.clampedToExtent()
    .applyingGaussianBlur(sigma: 14)
    .applyingFilter("CIColorMatrix", parameters: [
        "inputRVector": CIVector(x: 0, y: 0, z: 0, w: 0), "inputGVector": CIVector(x: 0, y: 0, z: 0, w: 0),
        "inputBVector": CIVector(x: 0, y: 0, z: 0, w: 0), "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 12),
        "inputBiasVector": CIVector(x: 1, y: 1, z: 1, w: -5.5),
    ])
    .applyingFilter("CIColorClamp")
    .cropped(to: raw.extent)
let smoothImage = CIContext().createCGImage(smooth, from: raw.extent)!
ctx.saveGState()
ctx.translateBy(x: 0, y: size); ctx.scaleBy(x: 1, y: -1) // undo the flip so the image lands upright
ctx.draw(smoothImage, in: CGRect(x: 0, y: 0, width: size, height: size))
ctx.restoreGState()

let image = ctx.makeImage()!
let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, image, nil)
guard CGImageDestinationFinalize(dest) else { fatalError("could not write \(out)") }
