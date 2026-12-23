import Foundation

struct Heap: ~Copyable {
    let base: UnsafeMutableRawPointer

    let size: Int

    init?(size: Int) {
        guard let mem = malloc(size) else {
            return nil
        }

        base = mem
        self.size = size
    }

    deinit {
        base.deallocate()
    }
}
