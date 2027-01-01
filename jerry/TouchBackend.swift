import AppKit

// The only file that touches Apple's private MultitouchSupport framework.
struct Touch { let x, y, pressure: Float }

private typealias Callback = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, Int32, Double, Int32) -> Int32
private typealias CreateList = @convention(c) () -> Unmanaged<CFArray>?
private typealias Register = @convention(c) (UnsafeMutableRawPointer, Callback) -> Void
private typealias Start = @convention(c) (UnsafeMutableRawPointer, Int32) -> Void
private typealias Stop = @convention(c) (UnsafeMutableRawPointer) -> Void

private let onFrame: Callback = { device, data, count, _, _ in
    var touches: [Touch] = []
    var garbled = false
    if let data = data {
        for i in 0..<Int(count) {
            let p = data + i * 96                       // MTTouch stride
            let state = p.load(fromByteOffset: 20, as: Int32.self)
            guard state == 3 || state == 4 else { continue }
            let touch = Touch(x: p.load(fromByteOffset: 32, as: Float.self),
            y: p.load(fromByteOffset: 36, as: Float.self),
            pressure: p.load(fromByteOffset: 48, as: Float.self))
            // coordinates far outside the pad mean Apple changed the struct layout
            if (-0.5...1.5).contains(touch.x), (-0.5...1.5).contains(touch.y) { touches.append(touch) }
            else { garbled = true }
        }
    }
    let id = Int(bitPattern: device)
    DispatchQueue.main.async {
        if garbled { Engine.shared.layoutFailed() } else { Engine.shared.handle(id, touches) }
    }
    return 0
}

final class MultitouchBackend {
    private static let lib = dlopen("/System/Library/PrivateFrameworks/MultitouchSupport.framework/MultitouchSupport", RTLD_NOW)
    private static func symbol<T>(_ name: String, _ type: T.Type) -> T? {
        guard let lib = lib, let s = dlsym(lib, name) else { return nil }
        return unsafeBitCast(s, to: type)
    }
    private let create = symbol("MTDeviceCreateList", CreateList.self)
    private let register = symbol("MTRegisterContactFrameCallback", Register.self)
    private let unregister = symbol("MTUnregisterContactFrameCallback", Register.self)
    private let begin = symbol("MTDeviceStart", Start.self)
    private let halt = symbol("MTDeviceStop", Stop.self)
    private var devices: [UnsafeMutableRawPointer] = []
    private var list: CFArray?

    var isSupported: Bool { create != nil && register != nil && unregister != nil && begin != nil && halt != nil }

    func start() -> Int {
        guard devices.isEmpty, let create = create, let register = register, let begin = begin,
              let array = create()?.takeRetainedValue() else { return devices.count }
        list = array
        for i in 0..<CFArrayGetCount(array) {
            guard let raw = CFArrayGetValueAtIndex(array, i) else { continue }
            let device = UnsafeMutableRawPointer(mutating: raw)
            register(device, onFrame)
            begin(device, 0)
            devices.append(device)
        }
        return devices.count
    }

    func changed() -> Bool {
        guard let now = create?()?.takeRetainedValue() else { return false }
        return CFArrayGetCount(now) != devices.count
    }

    func stop() {
        for d in devices { unregister?(d, onFrame); halt?(d) }
        devices = []
        list = nil
    }
}
