import Foundation

/// A wrapper that indicate calls passes through a syscall.
enum Allocator {
    /// Method to request memory from OS, using `mmap`.
    /// Providing generic arguments for mmap syscall.
    /// - Parameter size: size of memory in bytes.
    @inlinable
    static func requestMemory(of size: Int) throws -> UnsafeMutableRawPointer {
        let pointer = Foundation.mmap(
            nil,
            size,
            PROT_READ | PROT_WRITE,
            MAP_PRIVATE | MAP_ANON,
            -1,
            0
        )

        if pointer == MAP_FAILED {
            throw RequestMemoryFailure(error: errno)
        }

        guard let pointer else {
            throw RequestMemoryFailure(error: nil)
        }

        return pointer
    }

    @inlinable
    static func freeMemory(_ pointer: UnsafeMutableRawPointer, size: Int) throws {
        let result = munmap(pointer, size)

        if result == -1 {
            throw FreeRequestMemoryFailure(error: errno)
        }
    }

//    void *mmap(void *addr, size_t len, int prot, int flags, int fildes, off_t off);
    private func mmap(_ size: UInt) throws -> UnsafeMutableRawPointer {
        let pointer = Foundation.mmap(
            nil,
            Int(size),
            PROT_READ | PROT_WRITE,
            MAP_PRIVATE | MAP_ANON,
            -1,
            0
        )

        if pointer == MAP_FAILED {
            throw RequestMemoryFailure(error: errno)
        }

        guard let pointer else {
            throw RequestMemoryFailure(error: nil)
        }

        return pointer
    }
}

struct PROT: OptionSet {
    public let rawValue: Int32

    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }

    /// Page can be read.
    static let read = PROT(rawValue: PROT_READ)

    // Page can be written.
    static let write = PROT(rawValue: PROT_WRITE)

    // Page can be executed.
    static let execute = PROT(rawValue: PROT_EXEC)

    // Page cannot be accessed.
    static let unaccessable = PROT(rawValue: PROT_NONE)
}
