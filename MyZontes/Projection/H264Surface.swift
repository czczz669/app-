// MyZontesClone/MyZontes/Projection/H264Surface.swift
// H264 视频渲染（复刻自 DaxianPlay 的 H264Surface + H264AnnexB）
import Foundation
import VideoToolbox
import CoreVideo

/// H264 AnnexB 工具（复刻 H264AnnexB）
enum H264AnnexB {
    /// 从 AVCC 格式转换到 AnnexB
    static func convertFromAVCC(_ data: Data) throws -> Data {
        // AVCC: [4字节长度][NAL]... → AnnexB: [0x00000001][NAL]...
        var output = Data()
        var offset = data.startIndex
        let startCode = Data([0x00, 0x00, 0x00, 0x01])

        while offset + 4 <= data.endIndex {
            let len = Int(data[offset]) << 24
                    | Int(data[offset + 1]) << 16
                    | Int(data[offset + 2]) << 8
                    | Int(data[offset + 3])
            offset += 4
            guard offset + len <= data.endIndex else { break }
            output.append(startCode)
            output.append(data.subdata(in: offset..<(offset + len)))
            offset += len
        }
        return output
    }

    /// 判断是否含指定类型的 NAL
    static func containsNAL(type: UInt8, in data: Data) -> Bool {
        // 遍历 AnnexB start code，检查 NAL header 类型
        var i = data.startIndex
        while i + 4 < data.endIndex {
            if data[i] == 0, data[i+1] == 0, data[i+2] == 1 {
                let nalType = data[i+3] & 0x1F
                if nalType == type { return true }
            }
            i += 1
        }
        return false
    }
}

/// H264 视频渲染表面（复刻 H264Surface）
final class H264Surface {
    private var decompressionSession: VTDecompressionSession?

    /// 解码并渲染一帧 H264 数据
    func decode(_ data: Data, keyframe: Bool) {
        // AnnexB 转换
        guard let annexB = try? H264AnnexB.convertFromAVCC(data) else { return }

        // 用 CMBlockBuffer + CMSampleBuffer 送入解码
        // （完整实现需 CMVideoFormatDescription + VTDecompressionSession 配置）
        // 此处为骨架，实机接入时补全 VideoToolbox 解码回调
        _ = annexB
    }

    /// 请求关键帧（IDR）
    func requestKeyframe() {
        // CarPlay 每会话发一个 IDR，请求新 IDR 以修剪旧数据
    }
}
