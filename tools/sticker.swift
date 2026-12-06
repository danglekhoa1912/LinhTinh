import Foundation
import Vision
import CoreImage
import CoreImage.CIFilterBuiltins
import ImageIO
import UniformTypeIdentifiers

// usage: sticker <in.jpg> <out.png> [minAreaFraction]
let args = CommandLine.arguments
let inURL = URL(fileURLWithPath: args[1]), outURL = URL(fileURLWithPath: args[2])
let minFrac = args.count > 3 ? Double(args[3])! : 0.04

let ctx = CIContext()
guard let src = CIImage(contentsOf: inURL, options: [.applyOrientationProperty: true]) else { fatalError("load") }
let handler = VNImageRequestHandler(ciImage: src)
let req = VNGenerateForegroundInstanceMaskRequest()
try handler.perform([req])
guard let obs = req.results?.first else { fatalError("no foreground") }

// keep instances whose area is a meaningful fraction of the frame (drops crumbs / small clutter)
let W = Int(src.extent.width), H = Int(src.extent.height)
var keep = IndexSet()
for idx in obs.allInstances {
  let m = try obs.generateScaledMaskForImage(forInstances: [idx], from: handler)
  CVPixelBufferLockBaseAddress(m, .readOnly)
  let w = CVPixelBufferGetWidth(m), h = CVPixelBufferGetHeight(m), bpr = CVPixelBufferGetBytesPerRow(m)
  let base = CVPixelBufferGetBaseAddress(m)!
  var on = 0
  for y in stride(from: 0, to: h, by: 2) { let row = base.advanced(by: y * bpr).assumingMemoryBound(to: Float32.self)
    for x in stride(from: 0, to: w, by: 2) where row[x] > 0.5 { on += 1 } }
  CVPixelBufferUnlockBaseAddress(m, .readOnly)
  let frac = Double(on * 4) / Double(w * h)
  FileHandle.standardError.write("instance \(idx): \(String(format: "%.3f", frac))\n".data(using: .utf8)!)
  if frac >= minFrac { keep.insert(idx) }
}
let maskBuf = try obs.generateScaledMaskForImage(forInstances: keep, from: handler)
var mask = CIImage(cvPixelBuffer: maskBuf)
// "locket" mode: drop the caption pill band at the bottom and the heart icon top-right
if args.count > 4 && args[4] == "locket" {
  let E = src.extent
  var allow = CIImage(color: .white).cropped(to: CGRect(x: 0, y: E.height * 0.165, width: E.width, height: E.height * 0.835))
  allow = CIImage(color: .black).cropped(to: CGRect(x: E.width * 0.83, y: E.height * 0.83, width: E.width * 0.17, height: E.height * 0.17)).composited(over: allow)
  allow = allow.composited(over: CIImage(color: .black).cropped(to: E))
  let mul = CIFilter.multiplyCompositing(); mul.inputImage = mask; mul.backgroundImage = allow
  mask = mul.outputImage!.cropped(to: E)
}

// subject on transparent
let clear = CIImage(color: .clear).cropped(to: src.extent)
let blend = CIFilter.blendWithMask(); blend.inputImage = src; blend.backgroundImage = clear; blend.maskImage = mask
let subject = blend.outputImage!

// sticker rims: white inner rim + ink outer rim, smoothed
let unit = Float(max(W, H)) / 900
func rim(_ r: Float, _ color: CIColor) -> CIImage {
  let dil = CIFilter.morphologyMaximum(); dil.inputImage = mask; dil.radius = r * unit
  let blur = CIFilter.gaussianBlur(); blur.inputImage = dil.outputImage!; blur.radius = 1.2 * unit
  let thr = CIFilter.colorMatrix(); thr.inputImage = blur.outputImage!
  thr.rVector = CIVector(x: 0, y: 0, z: 0, w: 0); thr.gVector = CIVector(x: 0, y: 0, z: 0, w: 0); thr.bVector = CIVector(x: 0, y: 0, z: 0, w: 0)
  thr.aVector = CIVector(x: 3, y: 0, z: 0, w: 0); thr.biasVector = CIVector(x: 0, y: 0, z: 0, w: -1)
  let a = thr.outputImage!.cropped(to: src.extent.insetBy(dx: -40 * CGFloat(unit), dy: -40 * CGFloat(unit)))
  let fill = CIImage(color: color).cropped(to: a.extent)
  let b = CIFilter.blendWithAlphaMask(); b.inputImage = fill; b.backgroundImage = CIImage(color: .clear).cropped(to: a.extent); b.maskImage = a
  return b.outputImage!
}
let ink = rim(18, CIColor(red: 0.078, green: 0.078, blue: 0.078))
let white = rim(14, CIColor(red: 1, green: 1, blue: 1))
let out = subject.composited(over: white.composited(over: ink))

// render, then crop to the non-transparent bounds
let ext = out.extent.integral
guard let cg = ctx.createCGImage(out, from: ext) else { fatalError("render") }
let cw = cg.width, ch = cg.height
var px = [UInt8](repeating: 0, count: cw * ch * 4)
let cs = CGColorSpaceCreateDeviceRGB()
let bctx = CGContext(data: &px, width: cw, height: ch, bitsPerComponent: 8, bytesPerRow: cw * 4, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
bctx.draw(cg, in: CGRect(x: 0, y: 0, width: cw, height: ch))
var minX = cw, minY = ch, maxX = 0, maxY = 0
for y in 0..<ch { for x in 0..<cw where px[(y * cw + x) * 4 + 3] > 8 { minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y) } }
let pad = 4
let crop = CGRect(x: max(0, minX - pad), y: max(0, minY - pad), width: min(cw, maxX + pad) - max(0, minX - pad), height: min(ch, maxY + pad) - max(0, minY - pad))
let cropped = bctx.makeImage()!.cropping(to: crop)!

// downscale to 640px max side
let s = 640.0 / Double(max(cropped.width, cropped.height))
let tw = Int(Double(cropped.width) * min(1, s)), th = Int(Double(cropped.height) * min(1, s))
let sctx = CGContext(data: nil, width: tw, height: th, bitsPerComponent: 8, bytesPerRow: 0, space: cs, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
sctx.interpolationQuality = .high
sctx.draw(cropped, in: CGRect(x: 0, y: 0, width: tw, height: th))
let dest = CGImageDestinationCreateWithURL(outURL as CFURL, UTType.png.identifier as CFString, 1, nil)!
CGImageDestinationAddImage(dest, sctx.makeImage()!, nil)
CGImageDestinationFinalize(dest)
print("ok \(tw)x\(th) kept \(Array(keep))")
