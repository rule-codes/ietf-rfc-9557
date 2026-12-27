internal import ASCII

extension ASCII.Code {

    init(validated byte: UInt8) {
        self.init(byte & 0x7F)
    }
}
