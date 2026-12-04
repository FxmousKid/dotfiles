// latprobe <window-title-substring> <samples> <out.txt> [settle_ms]
// Finds the on-screen window whose title contains <title>, captures the screen
// region it covers (composited pixels: blur, transparency, everything), sends
// real key events to its process and measures key-post -> first displayed frame
// with new content. Alternates "a" and Backspace so the line never grows.
import Foundation
import ScreenCaptureKit
import CoreGraphics
import CoreMedia
import AppKit

final class FrameWatcher: NSObject, SCStreamOutput {
    private let lock = NSLock()
    private var waitingSince: UInt64 = 0
    private var waiting = false
    private var cont: CheckedContinuation<UInt64?, Never>?

    func stream(_ stream: SCStream, didOutputSampleBuffer sb: CMSampleBuffer, of type: SCStreamOutputType) {
        guard type == .screen,
              let atts = CMSampleBufferGetSampleAttachmentsArray(sb, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]],
              let info = atts.first,
              let raw = info[.status] as? Int, SCFrameStatus(rawValue: raw) == .complete
        else { return }
        let display = (info[.displayTime] as? UInt64) ?? mach_absolute_time()
        lock.lock(); defer { lock.unlock() }
        if waiting, display > waitingSince, let c = cont {
            waiting = false; cont = nil
            c.resume(returning: display)
        }
    }
    func nextFrame(after t: UInt64, timeout: Double) async -> UInt64? {
        await withCheckedContinuation { (c: CheckedContinuation<UInt64?, Never>) in
            lock.lock(); waitingSince = t; waiting = true; cont = c; lock.unlock()
            DispatchQueue.global().asyncAfter(deadline: .now() + timeout) { [weak self] in
                guard let self else { return }
                self.lock.lock()
                if self.waiting, let c = self.cont { self.waiting = false; self.cont = nil; self.lock.unlock(); c.resume(returning: nil) }
                else { self.lock.unlock() }
            }
        }
    }
}

func machToMs(_ d: UInt64) -> Double {
    var tb = mach_timebase_info_data_t(); mach_timebase_info(&tb)
    return Double(d) * Double(tb.numer) / Double(tb.denom) / 1e6
}

@main struct Main {
    static func main() async throws {
        let a = CommandLine.arguments
        guard a.count >= 4 else { print("usage: latprobe <title> <samples> <out> [settle_ms]"); exit(2) }
        let title = a[1], samples = Int(a[2]) ?? 40, out = a[3]
        let settle = Double(a.count > 4 ? a[4] : "150")! / 1000
        let mode = a.count > 5 ? a[5] : "type"
        var log = ""
        func note(_ s: String) { log += s + "\n"; try? log.write(toFile: out, atomically: true, encoding: .utf8) }

        // Wait for the target window to exist and be on screen.
        var win: SCWindow?; var disp: SCDisplay?
        for _ in 0..<150 {
            let content = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: true)
            if let w = content.windows.first(where: { ($0.title ?? "").contains(title) }) {
                win = w
                disp = content.displays.first(where: { $0.frame.intersects(w.frame) }) ?? content.displays.first
                break
            }
            try await Task.sleep(nanoseconds: 100_000_000)
        }
        guard let w = win, let d = disp, let app = w.owningApplication else { note("ERROR: window '\(title)' not found"); exit(1) }
        let pid = app.processID
        note("window '\(w.title ?? "")' pid=\(pid) frame=\(w.frame) display=\(d.displayID) \(d.width)x\(d.height)")

        // Capture the composited screen region under the window (includes blur).
        let filter = SCContentFilter(display: d, excludingWindows: [])
        let cfg = SCStreamConfiguration()
        var r = w.frame.offsetBy(dx: -d.frame.origin.x, dy: -d.frame.origin.y)
        r = r.intersection(CGRect(x: 0, y: 0, width: d.frame.width, height: d.frame.height))
        cfg.sourceRect = r
        cfg.width = Int(r.width); cfg.height = Int(r.height)
        cfg.minimumFrameInterval = CMTime(value: 1, timescale: 240)
        cfg.queueDepth = 5
        cfg.showsCursor = false
        let watcher = FrameWatcher()
        let stream = SCStream(filter: filter, configuration: cfg, delegate: nil)
        try stream.addStreamOutput(watcher, type: .screen, sampleHandlerQueue: DispatchQueue(label: "frames", qos: .userInteractive))
        try await stream.startCapture()
        try await Task.sleep(nanoseconds: 1_500_000_000)

        let src = CGEventSource(stateID: .hidSystemState)
        func press(_ key: CGKeyCode) {
            CGEvent(keyboardEventSource: src, virtualKey: key, keyDown: true)?.postToPid(pid)
            CGEvent(keyboardEventSource: src, virtualKey: key, keyDown: false)?.postToPid(pid)
        }
        var lat: [Double] = []; var miss = 0
        for i in 0..<samples {
            try await Task.sleep(nanoseconds: UInt64(settle * 1e9))
            if mode == "enter" {
                press(37); press(1)   // "ls" (not timed)
                try await Task.sleep(nanoseconds: UInt64(settle * 1e9))
            }
            let t0 = mach_absolute_time()
            if mode == "enter" { press(36) /* Return */ } else { press(i % 2 == 0 ? 0 /* a */ : 51 /* backspace */) }
            if let t1 = await watcher.nextFrame(after: t0, timeout: 1.0) { lat.append(machToMs(t1 - t0)) } else { miss += 1 }
        }
        try? await stream.stopCapture()
        lat.sort()
        func pct(_ p: Double) -> Double { lat.isEmpty ? .nan : lat[min(lat.count - 1, Int(Double(lat.count - 1) * p))] }
        note(String(format: "RESULT n=%d miss=%d  min %.1f  med %.1f  p90 %.1f  max %.1f ms", lat.count, miss, lat.first ?? .nan, pct(0.5), pct(0.9), lat.last ?? .nan))
        exit(0)
    }
}
