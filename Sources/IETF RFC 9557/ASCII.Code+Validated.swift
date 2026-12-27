internal import ASCII

extension ASCII.Code {

    init(validated byte: UInt8) {
        let code = byte & 0x7F
        self.init(code)
    }
}
