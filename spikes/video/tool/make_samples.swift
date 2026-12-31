import AVFoundation
import CoreText
import Foundation

struct Sample {
  let name: String
  let codec: AVVideoCodecType
  let width: Int
  let height: Int
  let rate: Int
  var isVertical = false
  var type: AVFileType { name.hasSuffix("mp4") ? .mp4 : .mov }
}

let seconds = 20
let soundRate = 48000
let samples = [
  Sample(name: "1-h264-1080p30.mp4", codec: .h264, width: 1920, height: 1080, rate: 30),
  Sample(name: "2-h264-1080p60.mp4", codec: .h264, width: 1920, height: 1080, rate: 60),
  Sample(name: "3-hevc-1080p60.mov", codec: .hevc, width: 1920, height: 1080, rate: 60),
  Sample(name: "4-hevc-4k30.mov", codec: .hevc, width: 3840, height: 2160, rate: 30),
  Sample(
    name: "5-hevc-vertical.mov", codec: .hevc, width: 1920, height: 1080, rate: 30,
    isVertical: true),
]

func draw(_ sample: Sample, frame: Int, in buffer: CVPixelBuffer) {
  CVPixelBufferLockBaseAddress(buffer, [])
  defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
  let width = CGFloat(sample.width)
  let height = CGFloat(sample.height)
  guard
    let context = CGContext(
      data: CVPixelBufferGetBaseAddress(buffer), width: sample.width, height: sample.height,
      bitsPerComponent: 8, bytesPerRow: CVPixelBufferGetBytesPerRow(buffer),
      space: CGColorSpaceCreateDeviceRGB(),
      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
        | CGBitmapInfo.byteOrder32Little.rawValue)
  else { return }
  let isBeep = frame % sample.rate < sample.rate / 10
  context.setFillColor(
    isBeep
      ? CGColor(red: 0.9, green: 0.6, blue: 0.2, alpha: 1)
      : CGColor(red: 0.1, green: 0.15, blue: 0.3, alpha: 1))
  context.fill(CGRect(x: 0, y: 0, width: width, height: height))
  context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
  let step = CGFloat(frame % (sample.rate * 4)) / CGFloat(sample.rate * 4)
  context.fill(CGRect(x: step * width, y: 0, width: width / 60, height: height))
  let font = CTFontCreateWithName("Menlo-Bold" as CFString, height / 4, nil)
  let text = NSAttributedString(
    string: String(format: "%02d:%02d", frame / sample.rate, frame % sample.rate),
    attributes: [
      NSAttributedString.Key(kCTFontAttributeName as String): font,
      NSAttributedString.Key(kCTForegroundColorAttributeName as String): CGColor(
        red: 1, green: 1, blue: 1, alpha: 1),
    ])
  context.textPosition = CGPoint(x: width * 0.1, y: height * 0.4)
  CTLineDraw(CTLineCreateWithAttributedString(text), context)
}

func beep(second: Int) -> CMSampleBuffer? {
  var data = [Int16](repeating: 0, count: soundRate)
  for index in 0..<(soundRate / 10) {
    data[index] = Int16(sin(Double(index) * 2 * .pi * 880 / Double(soundRate)) * 9000)
  }
  let size = data.count * 2
  var format = AudioStreamBasicDescription(
    mSampleRate: Double(soundRate), mFormatID: kAudioFormatLinearPCM,
    mFormatFlags: kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked,
    mBytesPerPacket: 2, mFramesPerPacket: 1, mBytesPerFrame: 2, mChannelsPerFrame: 1,
    mBitsPerChannel: 16, mReserved: 0)
  var description: CMAudioFormatDescription?
  CMAudioFormatDescriptionCreate(
    allocator: nil, asbd: &format, layoutSize: 0, layout: nil, magicCookieSize: 0,
    magicCookie: nil, extensions: nil, formatDescriptionOut: &description)
  var block: CMBlockBuffer?
  CMBlockBufferCreateWithMemoryBlock(
    allocator: nil, memoryBlock: nil, blockLength: size, blockAllocator: nil,
    customBlockSource: nil, offsetToData: 0, dataLength: size,
    flags: kCMBlockBufferAssureMemoryNowFlag, blockBufferOut: &block)
  guard let block, let description else { return nil }
  CMBlockBufferReplaceDataBytes(
    with: data, blockBuffer: block, offsetIntoDestination: 0, dataLength: size)
  var sound: CMSampleBuffer?
  CMAudioSampleBufferCreateReadyWithPacketDescriptions(
    allocator: nil, dataBuffer: block, formatDescription: description,
    sampleCount: data.count,
    presentationTimeStamp: CMTime(value: CMTimeValue(second), timescale: 1),
    packetDescriptions: nil, sampleBufferOut: &sound)
  return sound
}

func write(_ sample: Sample, to url: URL) throws {
  try? FileManager.default.removeItem(at: url)
  let writer = try AVAssetWriter(outputURL: url, fileType: sample.type)
  let video = AVAssetWriterInput(
    mediaType: .video,
    outputSettings: [
      AVVideoCodecKey: sample.codec, AVVideoWidthKey: sample.width,
      AVVideoHeightKey: sample.height,
    ])
  if sample.isVertical {
    video.transform = CGAffineTransform(rotationAngle: .pi / 2)
      .concatenating(CGAffineTransform(translationX: CGFloat(sample.height), y: 0))
  }
  let audio = AVAssetWriterInput(
    mediaType: .audio,
    outputSettings: [
      AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: soundRate,
      AVNumberOfChannelsKey: 1, AVEncoderBitRateKey: 96000,
    ])
  let adaptor = AVAssetWriterInputPixelBufferAdaptor(
    assetWriterInput: video,
    sourcePixelBufferAttributes: [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
      kCVPixelBufferWidthKey as String: sample.width,
      kCVPixelBufferHeightKey as String: sample.height,
    ])
  writer.add(video)
  writer.add(audio)
  guard writer.startWriting() else { throw writer.error ?? CocoaError(.fileWriteUnknown) }
  writer.startSession(atSourceTime: .zero)

  let group = DispatchGroup()
  let queue = DispatchQueue(label: "video")
  let soundQueue = DispatchQueue(label: "sound")
  var frame = 0
  var second = 0
  group.enter()
  video.requestMediaDataWhenReady(on: queue) {
    while video.isReadyForMoreMediaData {
      guard frame < seconds * sample.rate, writer.status == .writing,
        let pool = adaptor.pixelBufferPool
      else {
        video.markAsFinished()
        group.leave()
        return
      }
      var buffer: CVPixelBuffer?
      CVPixelBufferPoolCreatePixelBuffer(nil, pool, &buffer)
      if let buffer {
        draw(sample, frame: frame, in: buffer)
        adaptor.append(
          buffer,
          withPresentationTime: CMTime(
            value: CMTimeValue(frame), timescale: CMTimeScale(sample.rate)))
      }
      frame += 1
    }
  }
  group.enter()
  audio.requestMediaDataWhenReady(on: soundQueue) {
    while audio.isReadyForMoreMediaData {
      guard second < seconds, writer.status == .writing, let sound = beep(second: second) else {
        audio.markAsFinished()
        group.leave()
        return
      }
      audio.append(sound)
      second += 1
    }
  }
  group.wait()
  let done = DispatchSemaphore(value: 0)
  writer.finishWriting { done.signal() }
  done.wait()
  if writer.status != .completed { throw writer.error ?? CocoaError(.fileWriteUnknown) }
}

let folder = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
var failures = 0
for sample in samples {
  do {
    try write(sample, to: folder.appendingPathComponent(sample.name))
    print("Creado \(sample.name)")
  } catch {
    failures += 1
    try? FileManager.default.removeItem(at: folder.appendingPathComponent(sample.name))
    print("NO SE PUDO crear \(sample.name): \(error)")
  }
}
if failures > 0 { exit(1) }
try Data((0..<200_000).map { UInt8(truncatingIfNeeded: $0 &* 31) })
  .write(to: folder.appendingPathComponent("6-danado.mp4"))
print("Creado 6-danado.mp4")
