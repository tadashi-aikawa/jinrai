import CoreGraphics
import Foundation
import JinraiCore
import Testing

@testable import JinraiPlatform

@Suite("WindowEnumerator")
struct WindowEnumeratorTests {
    private func window(_ id: UInt32, pid: pid_t, title: String) -> [String: Any] {
        [
            kCGWindowLayer as String: 0,
            kCGWindowNumber as String: NSNumber(value: id),
            kCGWindowOwnerPID as String: NSNumber(value: pid),
            kCGWindowOwnerName as String: "App",
            kCGWindowName as String: title,
            kCGWindowBounds as String: ["X": 166, "Y": -78, "Width": 64, "Height": 64] as [String: CGFloat],
        ]
    }

    @Test("同じPIDのウィンドウが離れていても順序と全属性を保ち、取得失敗も含めてPIDごとに1回だけ問い合わせる")
    func reusesBundleIDPerPID() {
        var hidden = window(1, pid: 10, title: "Hidden")
        hidden[kCGWindowAlpha as String] = 0.0
        let list = [
            hidden,
            window(2, pid: 20, title: "A"),
            window(3, pid: 30, title: "B"),
            window(4, pid: 20, title: "C"),
            window(5, pid: 30, title: "D"),
        ]
        var calls: [pid_t] = []
        let result = WindowEnumerator.windows(from: list, focusedPid: 20) { pid in
            calls.append(pid)
            return pid == 20 ? "app.id" : nil
        }

        let frame = CGRect(x: 166, y: -78, width: 64, height: 64)
        let expected = [
            WindowInfo(id: 2, pid: 20, bundleID: "app.id", appName: "App", title: "A", frame: frame, isFocused: true),
            WindowInfo(id: 3, pid: 30, appName: "App", title: "B", frame: frame),
            WindowInfo(id: 4, pid: 20, bundleID: "app.id", appName: "App", title: "C", frame: frame),
            WindowInfo(id: 5, pid: 30, appName: "App", title: "D", frame: frame),
        ]
        #expect(result == expected)
        #expect(calls == [20, 30])
    }

    @Test("次の列挙では成功したPIDも失敗したPIDも問い合わせ直す")
    func looksUpAgainOnNextEnumeration() {
        let list = [window(1, pid: 20, title: "A"), window(2, pid: 30, title: "B")]
        let first = WindowEnumerator.windows(from: list, focusedPid: nil) { $0 == 20 ? "old" : nil }
        let second = WindowEnumerator.windows(from: list, focusedPid: nil) { $0 == 20 ? "new" : "found" }
        #expect(first.map(\.bundleID) == ["old", nil])
        #expect(second.map(\.bundleID) == ["new", "found"])
    }
}
