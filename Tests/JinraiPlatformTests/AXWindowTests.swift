import ApplicationServices
import Foundation
import Testing

@testable import JinraiPlatform

@Suite("AXWindow")
struct AXWindowTests {
    @Test("有効ならフレーム書き込みの間だけ無効にする。設定がエラーを返しても復元する",
        arguments: [AXError.success, .notImplemented])
    func restoresEnhancedUI(result: AXError) {
        var events: [String] = []
        AXWindow.withEnhancedUIDisabled(
            currentValue: kCFBooleanTrue,
            setEnabled: { enabled in
                events.append(enabled ? "on" : "off")
                return result
            }
        ) {
            events.append("frame")
        }
        #expect(events == ["off", "frame", "on"])
    }

    @Test("無効、読み取り失敗、真偽値以外なら属性を書き換えずフレームだけ書き込む")
    func leavesEnhancedUIAlone() {
        let values: [CFTypeRef?] = [kCFBooleanFalse, nil, NSNumber(value: 1)]
        for value in values {
            var frames = 0
            AXWindow.withEnhancedUIDisabled(
                currentValue: value,
                setEnabled: { _ in
                    Issue.record("属性への書き込みが発生した")
                    return .success
                }
            ) {
                frames += 1
            }
            #expect(frames == 1)
        }
    }

    @Test("フレーム書き込みが失敗しても有効に戻す")
    func restoresAfterFailure() {
        struct WriteFailure: Error {}
        var writes: [Bool] = []
        #expect(throws: WriteFailure.self) {
            try AXWindow.withEnhancedUIDisabled(
                currentValue: kCFBooleanTrue,
                setEnabled: { enabled in
                    writes.append(enabled)
                    return .success
                }
            ) {
                throw WriteFailure()
            }
        }
        #expect(writes == [false, true])
    }
}
