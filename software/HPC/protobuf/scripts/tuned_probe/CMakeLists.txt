cmake_minimum_required(VERSION 3.16)
project(protobuf_tuned_probe LANGUAGES CXX)

# Build-stage functional probe for the optimized Protobuf variant. It is not a
# performance measurement: it compiles protobuf's own generated code against the
# tuned headers with the tuned ISA flags, then round-trips every tuned path so a
# broken kernel fails the build instead of producing plausible-looking numbers.
if(NOT IS_DIRECTORY "${BENCHMARK_SOURCE_DIR}")
  message(FATAL_ERROR "BENCHMARK_SOURCE_DIR must point to the pinned protobuf-benchmark directory")
endif()

find_package(Protobuf CONFIG REQUIRED)

# Protos that ship with the pinned AccLibBenchmark suite.
set(BENCHMARK_PROTOS repeated_int32 repeated_uint32 repeated_sint32 repeated_uint64 string)
# Probe-only protos (repeated string and map, which the 168 cases never use).
set(PROBE_PROTOS probe_messages)

set(GENERATED_SOURCES)
foreach(NAME IN LISTS BENCHMARK_PROTOS)
  set(PROTO_DIR "${BENCHMARK_SOURCE_DIR}")
  set(PROTO_SOURCE "${PROTO_DIR}/${NAME}.proto")
  set(GENERATED_SOURCE "${CMAKE_CURRENT_BINARY_DIR}/${NAME}.pb.cc")
  set(GENERATED_HEADER "${CMAKE_CURRENT_BINARY_DIR}/${NAME}.pb.h")
  add_custom_command(
    OUTPUT "${GENERATED_SOURCE}" "${GENERATED_HEADER}"
    COMMAND protobuf::protoc
      "--proto_path=${PROTO_DIR}"
      "--cpp_out=${CMAKE_CURRENT_BINARY_DIR}"
      "${PROTO_SOURCE}"
    DEPENDS "${PROTO_SOURCE}" protobuf::protoc
    VERBATIM
  )
  list(APPEND GENERATED_SOURCES "${GENERATED_SOURCE}")
endforeach()

foreach(NAME IN LISTS PROBE_PROTOS)
  set(PROTO_DIR "${CMAKE_CURRENT_SOURCE_DIR}")
  set(PROTO_SOURCE "${PROTO_DIR}/${NAME}.proto")
  set(GENERATED_SOURCE "${CMAKE_CURRENT_BINARY_DIR}/${NAME}.pb.cc")
  set(GENERATED_HEADER "${CMAKE_CURRENT_BINARY_DIR}/${NAME}.pb.h")
  add_custom_command(
    OUTPUT "${GENERATED_SOURCE}" "${GENERATED_HEADER}"
    COMMAND protobuf::protoc
      "--proto_path=${PROTO_DIR}"
      "--cpp_out=${CMAKE_CURRENT_BINARY_DIR}"
      "${PROTO_SOURCE}"
    DEPENDS "${PROTO_SOURCE}" protobuf::protoc
    VERBATIM
  )
  list(APPEND GENERATED_SOURCES "${GENERATED_SOURCE}")
endforeach()

add_executable(protobuf_tuned_probe probe.cpp ${GENERATED_SOURCES})
target_compile_features(protobuf_tuned_probe PRIVATE cxx_std_23)
target_include_directories(protobuf_tuned_probe PRIVATE "${CMAKE_CURRENT_BINARY_DIR}")
target_link_libraries(protobuf_tuned_probe PRIVATE protobuf::libprotobuf)
