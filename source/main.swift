// SPDX-License-Identifier: AGPL-3.0-or-later
// trace WIDTH HEIGHT SAMPLES cx,cy,zoom,dist,ex,ey,exposure OUT FILE.metal... [-D NAME=VALUE]...
// OUT is a picture with 16 bits, or with PARTS=1 what colours can be put on later: see below.
import CoreGraphics
import Foundation
import ImageIO
import Metal

struct U { var w, h, frame, spp: UInt32; var cx, cy, zoom, dist: Float; var ex, ey, expo, row: Float }
var a = Array(CommandLine.arguments.dropFirst()), defines = ""
while let i = a.firstIndex(of: "-D") { defines += "#define " + a[i + 1].replacingOccurrences(of: "=", with: " ") + "\n"; a.removeSubrange(i...i + 1) }
let w = Int(a[0])!, h = Int(a[1])!, spp = Int(a[2])!, v = a[3].split(separator: ",").map { Float($0)! }, out = a[4]
let source = defines + a[5...].map { try! String(contentsOfFile: $0, encoding: .utf8) }.joined(separator: "\n")
let device = MTLCreateSystemDefaultDevice()!, queue = device.makeCommandQueue()!
func pipe(_ name: String) -> MTLComputePipelineState {
    do { return try device.makeComputePipelineState(function: device.makeLibrary(source: source, options: nil).makeFunction(name: name)!) } catch { print(error); exit(1) }
}
let trace = pipe("trace"), finish = pipe("finish"), parts = defines.contains("PARTS")
let sums = device.makeBuffer(length: w * h * 16 * (parts ? 3 : 1), options: .storageModeShared)!, done = device.makeBuffer(length: w * h * 8, options: .storageModeShared)!
memset(sums.contents(), 0, sums.length)
var u = U(w: UInt32(w), h: UInt32(h), frame: 0, spp: 1, cx: v[0], cy: v[1], zoom: v[2], dist: v[3], ex: v[4], ey: v[5], expo: v[6], row: 0)
func save(_ i: CGImage) {
    let file = CGImageDestinationCreateWithURL(URL(fileURLWithPath: out) as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(file, i, nil); CGImageDestinationFinalize(file)
}
func run(_ p: MTLComputePipelineState, _ rows: Int) {
    let c = queue.makeCommandBuffer()!, e = c.makeComputeCommandEncoder()!
    e.setComputePipelineState(p); e.setBuffer(sums, offset: 0, index: 0); e.setBytes(&u, length: MemoryLayout<U>.stride, index: 1); e.setBuffer(done, offset: 0, index: 2)
    e.dispatchThreads(MTLSize(width: w, height: rows, depth: 1), threadsPerThreadgroup: MTLSize(width: 8, height: 8, depth: 1)); e.endEncoding(); c.commit(); c.waitUntilCompleted()
    if let error = c.error { print(error); exit(1) }
}
// In strips and with a pause after each, so that the Mac can still draw its own windows.
let strip = max(64, 400_000 / w)
for i in 0..<spp {
    u.frame = UInt32(i + 1)
    for y in stride(from: 0, to: h, by: strip) { u.row = Float(y); run(trace, min(strip, h - y)); usleep(500) }
}
u.row = 0
if parts {
    // Six pictures in grey, one below another: light and shine (their roots, so that the dark ones keep their
    // steps), then how much of each point is of the main, second, dark and paper material. The rest is the tile.
    let n = w * h, from = sums.contents().assumingMemoryBound(to: Float.self), to = done.contents().assumingMemoryBound(to: UInt8.self)
    for i in 0..<n {
        let all = max(from[i * 4 + 3], 1), x = (n + i) * 4, light = (from[i * 4] + from[i * 4 + 1] + from[i * 4 + 2]) / 3
        let of = [(light / all / 2.5).squareRoot(), (from[x] / all).squareRoot(), from[x + 1] / all, from[x + 2] / all, from[x + 3] / all, from[(2 * n + i) * 4] / all]
        for (k, v) in of.enumerated() { to[k * n + i] = UInt8(min(max(v, 0), 1) * 255 + 0.5) }
    }
    let context = CGContext(data: done.contents(), width: w, height: h * 6, bitsPerComponent: 8, bytesPerRow: w, space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    save(context.makeImage()!)
    exit(0)
}
run(finish, h)
let context = CGContext(data: done.contents(), width: w, height: h, bitsPerComponent: 16, bytesPerRow: w * 8, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder16Little.rawValue)!
save(context.makeImage()!)
