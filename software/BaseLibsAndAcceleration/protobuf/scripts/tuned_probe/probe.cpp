// Round-trip probe for the Kunpeng Protobuf (aarch64/SVE2) build.
//
// The 168 measured cases only report throughput: neither the upstream benchmark
// nor Google Benchmark checks the bytes produced by the tuned code. This probe
// closes that gap for the tuned build. It compiles protobuf's own generated code
// against the tuned headers with the tuned ISA flags -- the same inline SVE2
// path the benchmark executes -- and round-trips the five tuned paths:
//   * packed int32 / packed uint64  -> SVE2 varint encode + decode kernels
//   * repeated string               -> aarch64 lookahead + AppendString +
//                                     StringBlock cache (libprotobuf, aarch64)
//   * map<string,string>            -> aarch64 insert path without the
//                                     redundant resize check (libprotobuf)
//   * SerializeToString/ParseFromString -> C++23 resize_and_overwrite path
// Every element is compared and a truncated buffer must be rejected, so a
// broken kernel fails the build instead of producing plausible-looking numbers.
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <string>

#include <google/protobuf/stubs/common.h>

#include "probe_messages.pb.h"
#include "repeated_int32.pb.h"
#include "repeated_sint32.pb.h"
#include "repeated_uint32.pb.h"
#include "repeated_uint64.pb.h"
#include "string.pb.h"

namespace {

int failures = 0;

void fail(const char* what, std::size_t count) {
    std::fprintf(stderr, "PROBE FAIL: %s (count=%zu)\n", what, count);
    ++failures;
}

void roundtrip_int32(std::size_t count) {
    pb::test::RepeatedInt32 input;
    std::uint32_t state = 0x9e3779b9u;
    for (std::size_t i = 0; i < count; ++i) {
        state = state * 1664525u + 1013904223u;
        input.add_numbers(static_cast<std::int32_t>(state & 0x7fffffffu));
    }
    const std::size_t byte_size = input.ByteSizeLong();
    if (byte_size == 0) {
        fail("int32 ByteSizeLong returned 0", count);
        return;
    }
    std::string buffer(byte_size, '\0');
    if (!input.SerializeToArray(buffer.data(), static_cast<int>(byte_size))) {
        fail("int32 SerializeToArray returned false", count);
        return;
    }
    if (buffer.size() != byte_size) {
        fail("int32 serialized size differs from ByteSizeLong", count);
        return;
    }
    pb::test::RepeatedInt32 output;
    if (!output.ParseFromArray(buffer.data(), static_cast<int>(buffer.size()))) {
        fail("int32 ParseFromArray returned false", count);
        return;
    }
    if (output.numbers_size() != input.numbers_size()) {
        fail("int32 element count mismatch", count);
        return;
    }
    for (int i = 0; i < input.numbers_size(); ++i) {
        if (output.numbers(i) != input.numbers(i)) {
            fail("int32 element mismatch", count);
            return;
        }
    }
    pb::test::RepeatedInt32 truncated;
    if (truncated.ParseFromArray(buffer.data(), static_cast<int>(buffer.size() - 1))) {
        fail("int32 truncated buffer was accepted", count);
    }
}

void roundtrip_uint32(std::size_t count) {
    pb::test::RepeatedUInt32 input;
    std::uint32_t state = 0x85ebca6bu;
    for (std::size_t i = 0; i < count; ++i) {
        state = state * 1103515245u + 12345u;
        input.add_numbers(state);
    }
    const std::size_t byte_size = input.ByteSizeLong();
    std::string buffer(byte_size, '\0');
    if (!input.SerializeToArray(buffer.data(), static_cast<int>(byte_size))) {
        fail("uint32 SerializeToArray returned false", count);
        return;
    }
    pb::test::RepeatedUInt32 output;
    if (!output.ParseFromArray(buffer.data(), static_cast<int>(buffer.size()))) {
        fail("uint32 ParseFromArray returned false", count);
        return;
    }
    if (output.numbers_size() != input.numbers_size()) {
        fail("uint32 element count mismatch", count);
        return;
    }
    for (int i = 0; i < input.numbers_size(); ++i) {
        if (output.numbers(i) != input.numbers(i)) {
            fail("uint32 element mismatch", count);
            return;
        }
    }
}

void roundtrip_sint32(std::size_t count) {
    pb::test::RepeatedSInt32 input;
    std::uint32_t state = 0xc2b2ae35u;
    for (std::size_t i = 0; i < count; ++i) {
        state = state * 1664525u + 1013904223u;
        // Negative and positive values: ZigZag decides the varint length.
        input.add_numbers(static_cast<std::int32_t>(state) >> 1);
    }
    const std::size_t byte_size = input.ByteSizeLong();
    std::string buffer(byte_size, '\0');
    if (!input.SerializeToArray(buffer.data(), static_cast<int>(byte_size))) {
        fail("sint32 SerializeToArray returned false", count);
        return;
    }
    pb::test::RepeatedSInt32 output;
    if (!output.ParseFromArray(buffer.data(), static_cast<int>(buffer.size()))) {
        fail("sint32 ParseFromArray returned false", count);
        return;
    }
    if (output.numbers_size() != input.numbers_size()) {
        fail("sint32 element count mismatch", count);
        return;
    }
    for (int i = 0; i < input.numbers_size(); ++i) {
        if (output.numbers(i) != input.numbers(i)) {
            fail("sint32 element mismatch", count);
            return;
        }
    }
}

void roundtrip_uint64(std::size_t count) {
    pb::test::RepeatedUInt64 input;
    std::uint64_t state = 0x2545f4914f6cdd1dULL;
    for (std::size_t i = 0; i < count; ++i) {
        state = state * 6364136223846793005ULL + 1442695040888963407ULL;
        input.add_numbers(state >> 1);
    }
    const std::size_t byte_size = input.ByteSizeLong();
    if (byte_size == 0) {
        fail("uint64 ByteSizeLong returned 0", count);
        return;
    }
    std::string buffer(byte_size, '\0');
    if (!input.SerializeToArray(buffer.data(), static_cast<int>(byte_size))) {
        fail("uint64 SerializeToArray returned false", count);
        return;
    }
    pb::test::RepeatedUInt64 output;
    if (!output.ParseFromArray(buffer.data(), static_cast<int>(buffer.size()))) {
        fail("uint64 ParseFromArray returned false", count);
        return;
    }
    if (output.numbers_size() != input.numbers_size()) {
        fail("uint64 element count mismatch", count);
        return;
    }
    for (int i = 0; i < input.numbers_size(); ++i) {
        if (output.numbers(i) != input.numbers(i)) {
            fail("uint64 element mismatch", count);
            return;
        }
    }
}

void roundtrip_string(std::size_t count, const char* label, const char* unit) {
    pb::test::Person input;
    std::string expected;
    for (std::size_t i = 0; i < count; ++i) {
        expected += unit;
    }
    input.set_email(expected);
    std::string buffer;
    if (!input.SerializeToString(&buffer)) {
        fail(label, count);
        return;
    }
    pb::test::Person output;
    if (!output.ParseFromString(buffer)) {
        fail(label, count);
        return;
    }
    if (output.email() != expected) {
        fail(label, count);
    }
}

void roundtrip_repeated_string(std::size_t count) {
    pb::probe::RepeatedString input;
    for (std::size_t i = 0; i < count; ++i) {
        input.add_items("entry-" + std::to_string(i) + "-\xe4\xb8\xad\xe6\x96\x87");
    }
    std::string buffer;
    if (!input.SerializeToString(&buffer)) {
        fail("repeated string SerializeToString returned false", count);
        return;
    }
    pb::probe::RepeatedString output;
    if (!output.ParseFromString(buffer)) {
        fail("repeated string ParseFromString returned false", count);
        return;
    }
    if (output.items_size() != input.items_size()) {
        fail("repeated string element count mismatch", count);
        return;
    }
    for (int i = 0; i < input.items_size(); ++i) {
        if (output.items(i) != input.items(i)) {
            fail("repeated string element mismatch", count);
            return;
        }
    }
}

void roundtrip_map(std::size_t count) {
    pb::probe::MapMessage input;
    for (std::size_t i = 0; i < count; ++i) {
        (*input.mutable_entries())["key-" + std::to_string(i)] =
            "value-" + std::to_string(i) + "-\xe4\xb8\xad\xe6\x96\x87";
    }
    std::string buffer;
    if (!input.SerializeToString(&buffer)) {
        fail("map SerializeToString returned false", count);
        return;
    }
    pb::probe::MapMessage output;
    if (!output.ParseFromString(buffer)) {
        fail("map ParseFromString returned false", count);
        return;
    }
    if (output.entries_size() != input.entries_size()) {
        fail("map entry count mismatch", count);
        return;
    }
    for (const auto& entry : input.entries()) {
        const auto found = output.entries().find(entry.first);
        if (found == output.entries().end() || found->second != entry.second) {
            fail("map entry mismatch", count);
            return;
        }
    }
}

}  // namespace

int main() {
#if defined(__ARM_FEATURE_SVE2)
    std::printf("__ARM_FEATURE_SVE2=1\n");
#else
    std::printf("__ARM_FEATURE_SVE2=0\n");
#endif
#if defined(__cpp_lib_string_resize_and_overwrite)
    std::printf("__cpp_lib_string_resize_and_overwrite=%ld\n",
                static_cast<long>(__cpp_lib_string_resize_and_overwrite));
#else
    std::printf("__cpp_lib_string_resize_and_overwrite=0\n");
#endif
#if defined(__aarch64__)
    std::printf("__aarch64__=1\n");
#else
    std::printf("__aarch64__=0\n");
#endif

    for (std::size_t count : {10u, 100u, 1000u, 10000u}) {
        roundtrip_int32(count);
        roundtrip_uint32(count);
        roundtrip_sint32(count);
        roundtrip_uint64(count);
        roundtrip_repeated_string(count);
        roundtrip_map(count);
        roundtrip_string(count, "ascii string round-trip mismatch", "a");
        roundtrip_string(count, "chinese string round-trip mismatch",
                         "\xe4\xb8\xad\xe6\x96\x87");
    }

    if (failures != 0) {
        std::printf("PROBE FAILED: %d check(s)\n", failures);
        return 1;
    }
    std::printf(
        "PROBE OK: packed int32/uint32/sint32/uint64, repeated string, map, ASCII/Chinese "
        "string round-trips at 10/100/1000/10000 (GOOGLE_PROTOBUF_VERSION=%d)\n",
        GOOGLE_PROTOBUF_VERSION);
    return 0;
}
