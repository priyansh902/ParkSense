#include <cstring>
#include <unity.h>

#include "ParkingZoneEvaluator.h"
#include "SensorProcessor.h"
#include "TelemetryFormatter.h"
#include "config.h"

using ParkSense::ParkingZone;
using ParkSense::ParkingZoneEvaluator;
using ParkSense::SensorMeasurement;
using ParkSense::SensorProcessor;
using ParkSense::TelemetryFormatter;
using ParkSense::TelemetrySnapshot;

namespace {
ParkingZoneEvaluator evaluator;
SensorProcessor processor;
TelemetryFormatter formatter;
}

void setUp() {
    evaluator.reset();
    processor.reset();
    formatter.resetSequence();
}

void tearDown() {}

// =============================================================================
// 6.1 ParkingZoneEvaluator Tests (16 cases)
// =============================================================================

void test_pze_safe_classification() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::SAFE),
                      static_cast<int>(evaluator.evaluate(true, 65.0f, false)));
}

void test_pze_caution_classification() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::CAUTION),
                      static_cast<int>(evaluator.evaluate(true, 40.0f, false)));
}

void test_pze_warning_classification() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 22.0f, false)));
}

void test_pze_danger_classification() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::DANGER),
                      static_cast<int>(evaluator.evaluate(true, 10.0f, false)));
}

void test_pze_exact_50cm_boundary() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::SAFE),
                      static_cast<int>(evaluator.evaluate(true, 50.1f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::CAUTION),
                      static_cast<int>(evaluator.evaluate(true, 50.0f, false)));
}

void test_pze_exact_30cm_boundary() {
    evaluator.evaluate(true, 40.0f, false);
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::CAUTION),
                      static_cast<int>(evaluator.evaluate(true, 30.1f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 30.0f, false)));
}

void test_pze_exact_15cm_boundary() {
    evaluator.evaluate(true, 25.0f, false);
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 15.1f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::DANGER),
                      static_cast<int>(evaluator.evaluate(true, 15.0f, false)));
}

void test_pze_hysteresis_while_approaching() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::SAFE),
                      static_cast<int>(evaluator.currentZone()));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::CAUTION),
                      static_cast<int>(evaluator.evaluate(true, 50.0f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 30.0f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::DANGER),
                      static_cast<int>(evaluator.evaluate(true, 15.0f, false)));
}

void test_pze_hysteresis_while_moving_away() {
    evaluator.evaluate(true, 10.0f, false);
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::DANGER),
                      static_cast<int>(evaluator.evaluate(true, 17.0f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 17.1f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 32.0f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::CAUTION),
                      static_cast<int>(evaluator.evaluate(true, 32.1f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::CAUTION),
                      static_cast<int>(evaluator.evaluate(true, 52.0f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::SAFE),
                      static_cast<int>(evaluator.evaluate(true, 52.1f, false)));
}

void test_pze_jitter_around_50cm_boundary() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::CAUTION),
                      static_cast<int>(evaluator.evaluate(true, 49.5f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::CAUTION),
                      static_cast<int>(evaluator.evaluate(true, 51.5f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::CAUTION),
                      static_cast<int>(evaluator.evaluate(true, 49.2f, false)));
}

void test_pze_jitter_around_30cm_boundary() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 29.5f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 31.8f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 29.7f, false)));
}

void test_pze_jitter_around_15cm_boundary() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::DANGER),
                      static_cast<int>(evaluator.evaluate(true, 14.5f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::DANGER),
                      static_cast<int>(evaluator.evaluate(true, 16.9f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::DANGER),
                      static_cast<int>(evaluator.evaluate(true, 14.2f, false)));
}

void test_pze_direct_transitions_between_distant_zones() {
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::DANGER),
                      static_cast<int>(evaluator.evaluate(true, 10.0f, false)));
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::SAFE),
                      static_cast<int>(evaluator.evaluate(true, 60.0f, false)));
}

void test_pze_invalid_measurement_handling() {
    evaluator.evaluate(true, 25.0f, false);
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(false, -1.0f, false)));
}

void test_pze_sensor_error_behavior() {
    evaluator.evaluate(true, 10.0f, false);
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::SENSOR_ERROR),
                      static_cast<int>(evaluator.evaluate(false, -1.0f, true)));
}

void test_pze_recovery_into_appropriate_zone() {
    evaluator.evaluate(false, -1.0f, true);
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::WARNING),
                      static_cast<int>(evaluator.evaluate(true, 22.0f, false)));
}

// =============================================================================
// 6.2 Sensor Recovery Tests (14 cases)
// =============================================================================

void test_sr_normal_sensor_operation() {
    SensorMeasurement m1 = processor.processSample(40.0f);
    TEST_ASSERT_TRUE(m1.valid);
    TEST_ASSERT_FALSE(m1.sensorError);
    TEST_ASSERT_FLOAT_WITHIN(0.01f, 40.0f, m1.distanceCm);
    TEST_ASSERT_EQUAL_UINT8(0, m1.consecutiveErrors);
}

void test_sr_first_invalid_reading() {
    SensorMeasurement m = processor.processSample(-1.0f);
    TEST_ASSERT_FALSE(m.valid);
    TEST_ASSERT_FALSE(m.sensorError);
    TEST_ASSERT_EQUAL_UINT8(1, m.consecutiveErrors);
}

void test_sr_four_consecutive_invalid_readings() {
    for (int i = 0; i < 4; ++i) {
        SensorMeasurement m = processor.processSample(-1.0f);
        TEST_ASSERT_FALSE(m.valid);
        TEST_ASSERT_FALSE(m.sensorError);
        TEST_ASSERT_EQUAL_UINT8(static_cast<uint8_t>(i + 1), m.consecutiveErrors);
    }
}

void test_sr_fifth_invalid_reading_enters_sensor_error() {
    for (int i = 0; i < 4; ++i) {
        processor.processSample(-1.0f);
    }
    SensorMeasurement m5 = processor.processSample(-1.0f);
    TEST_ASSERT_FALSE(m5.valid);
    TEST_ASSERT_TRUE(m5.sensorError);
    TEST_ASSERT_EQUAL_UINT8(5, m5.consecutiveErrors);
    TEST_ASSERT_TRUE(processor.isInErrorState());
}

void test_sr_first_valid_reading_does_not_recover() {
    for (int i = 0; i < 5; ++i) {
        processor.processSample(-1.0f);
    }
    SensorMeasurement r1 = processor.processSample(35.0f);
    TEST_ASSERT_FALSE(r1.valid);
    TEST_ASSERT_TRUE(r1.sensorError);
    TEST_ASSERT_EQUAL_UINT8(1, processor.recoveryValidCount());
}

void test_sr_second_valid_reading_does_not_recover() {
    for (int i = 0; i < 5; ++i) {
        processor.processSample(-1.0f);
    }
    processor.processSample(35.0f);
    SensorMeasurement r2 = processor.processSample(36.0f);
    TEST_ASSERT_FALSE(r2.valid);
    TEST_ASSERT_TRUE(r2.sensorError);
    TEST_ASSERT_EQUAL_UINT8(2, processor.recoveryValidCount());
}

void test_sr_third_consecutive_valid_reading_recovers() {
    for (int i = 0; i < 5; ++i) {
        processor.processSample(-1.0f);
    }
    processor.processSample(35.0f);
    processor.processSample(36.0f);
    SensorMeasurement r3 = processor.processSample(34.0f);
    TEST_ASSERT_TRUE(r3.valid);
    TEST_ASSERT_FALSE(r3.sensorError);
    TEST_ASSERT_FALSE(processor.isInErrorState());
}

void test_sr_invalid_reading_during_recovery_resets_counter() {
    for (int i = 0; i < 5; ++i) {
        processor.processSample(-1.0f);
    }
    processor.processSample(35.0f);
    processor.processSample(36.0f);
    TEST_ASSERT_EQUAL_UINT8(2, processor.recoveryValidCount());

    SensorMeasurement inv = processor.processSample(-1.0f);
    TEST_ASSERT_FALSE(inv.valid);
    TEST_ASSERT_TRUE(inv.sensorError);
    TEST_ASSERT_EQUAL_UINT8(0, processor.recoveryValidCount());
    TEST_ASSERT_EQUAL_UINT8(0, processor.validSampleCount());
}

void test_sr_three_fresh_valid_readings_required_after_reset() {
    for (int i = 0; i < 5; ++i) {
        processor.processSample(-1.0f);
    }
    processor.processSample(35.0f);
    processor.processSample(36.0f);
    processor.processSample(-1.0f);  // resets recovery counter

    TEST_ASSERT_FALSE(processor.processSample(40.0f).valid);
    TEST_ASSERT_FALSE(processor.processSample(41.0f).valid);
    SensorMeasurement r3 = processor.processSample(42.0f);
    TEST_ASSERT_TRUE(r3.valid);
    TEST_ASSERT_FALSE(r3.sensorError);
}

void test_sr_stale_pre_error_measurements_cannot_contaminate_recovery() {
    // Seed pre-error filter with 10 cm (DANGER)
    processor.processSample(10.0f);
    processor.processSample(10.0f);
    processor.processSample(10.0f);

    // Enter SENSOR_ERROR (clears filter)
    for (int i = 0; i < 5; ++i) {
        processor.processSample(-1.0f);
    }
    TEST_ASSERT_EQUAL_UINT8(0, processor.validSampleCount());

    // Recover with 60 cm (SAFE) readings; stale 10 cm must not appear
    processor.processSample(60.0f);
    processor.processSample(62.0f);
    SensorMeasurement recovered = processor.processSample(61.0f);
    TEST_ASSERT_TRUE(recovered.valid);
    TEST_ASSERT_FLOAT_WITHIN(0.01f, 61.0f, recovered.distanceCm);
}

void test_sr_error_counter_resets_after_successful_recovery() {
    for (int i = 0; i < 5; ++i) {
        processor.processSample(-1.0f);
    }
    processor.processSample(30.0f);
    processor.processSample(30.0f);
    SensorMeasurement recovered = processor.processSample(30.0f);
    TEST_ASSERT_TRUE(recovered.valid);
    TEST_ASSERT_EQUAL_UINT8(0, recovered.consecutiveErrors);
    TEST_ASSERT_EQUAL_UINT8(0, processor.consecutiveErrors());
}

void test_sr_invalid_readings_outside_recovery_do_not_incorrectly_trigger_error() {
    // 4 invalid readings, then 1 valid reading -> consecutiveErrors resets to 0
    for (int i = 0; i < 4; ++i) {
        processor.processSample(-1.0f);
    }
    SensorMeasurement valid = processor.processSample(45.0f);
    TEST_ASSERT_TRUE(valid.valid);
    TEST_ASSERT_FALSE(valid.sensorError);
    TEST_ASSERT_EQUAL_UINT8(0, valid.consecutiveErrors);

    // 1 more invalid reading must be error #1, not #5
    SensorMeasurement nextInv = processor.processSample(-1.0f);
    TEST_ASSERT_FALSE(nextInv.sensorError);
    TEST_ASSERT_EQUAL_UINT8(1, nextInv.consecutiveErrors);
}

void test_sr_sensor_errors_cannot_be_interpreted_as_safe() {
    for (int i = 0; i < 5; ++i) {
        processor.processSample(-1.0f);
    }
    SensorMeasurement err = processor.processSample(-1.0f);
    ParkingZone zone = evaluator.evaluate(err.valid, err.distanceCm, err.sensorError);
    TEST_ASSERT_EQUAL(static_cast<int>(ParkingZone::SENSOR_ERROR), static_cast<int>(zone));
    TEST_ASSERT_NOT_EQUAL(static_cast<int>(ParkingZone::SAFE), static_cast<int>(zone));
}

void test_sr_recovery_returns_correct_median_distance() {
    for (int i = 0; i < 5; ++i) {
        processor.processSample(-1.0f);
    }
    processor.processSample(100.0f);
    processor.processSample(20.0f);
    SensorMeasurement recovered = processor.processSample(50.0f);
    TEST_ASSERT_TRUE(recovered.valid);
    TEST_ASSERT_FLOAT_WITHIN(0.01f, 50.0f, recovered.distanceCm);
}

// =============================================================================
// 6.3 TelemetryFormatter Tests (16 cases)
// =============================================================================

void test_tf_json_serialization() {
    const TelemetrySnapshot snap{true, 24.5f, ParkingZone::WARNING, 0, 12340};
    char buf[128]{};
    const size_t len = TelemetryFormatter::formatJson(snap, 42, buf, sizeof(buf));
    TEST_ASSERT_GREATER_THAN(0, len);
    TEST_ASSERT_EQUAL_STRING("{\"v\":1,\"d\":24.5,\"z\":2,\"ok\":1,\"err\":0,\"seq\":42,\"ms\":12340}",
                             buf);
}

void test_tf_binary_serialization_and_size() {
    const TelemetrySnapshot snap{true, 24.5f, ParkingZone::WARNING, 0, 12340};
    uint8_t buf[20]{};
    const size_t len = TelemetryFormatter::formatBinary(snap, 42, buf, sizeof(buf));
    TEST_ASSERT_EQUAL(14, len);
    TEST_ASSERT_LESS_OR_EQUAL(20, len);
    TEST_ASSERT_EQUAL_UINT8(1, buf[0]);      // protocol version
    TEST_ASSERT_EQUAL_UINT8(0x01, buf[1]);   // flags: ok=1, err=0
    TEST_ASSERT_EQUAL_UINT8(2, buf[2]);      // WARNING
    TEST_ASSERT_EQUAL_UINT8(0, buf[3]);      // consecutiveErrors
    // 24.5 cm -> 245 (0x00F5) little-endian
    TEST_ASSERT_EQUAL_UINT8(0xF5, buf[4]);
    TEST_ASSERT_EQUAL_UINT8(0x00, buf[5]);
    // seq 42 (0x0000002A)
    TEST_ASSERT_EQUAL_UINT8(42, buf[6]);
    TEST_ASSERT_EQUAL_UINT8(0, buf[7]);
    // uptime 12340 (0x00003034)
    TEST_ASSERT_EQUAL_UINT8(0x34, buf[10]);
    TEST_ASSERT_EQUAL_UINT8(0x30, buf[11]);
}

void test_tf_protocol_version() {
    const TelemetrySnapshot snap{true, 60.0f, ParkingZone::SAFE, 0, 100};
    char jbuf[128]{};
    uint8_t bbuf[20]{};
    TelemetryFormatter::formatJson(snap, 1, jbuf, sizeof(jbuf));
    TelemetryFormatter::formatBinary(snap, 1, bbuf, sizeof(bbuf));
    TEST_ASSERT_NOT_NULL(std::strstr(jbuf, "\"v\":1"));
    TEST_ASSERT_EQUAL_UINT8(1, bbuf[0]);
}

void test_tf_zone_serializations() {
    char buf[128]{};
    TelemetryFormatter::formatJson({true, 60.0f, ParkingZone::SAFE, 0, 10}, 1, buf, sizeof(buf));
    TEST_ASSERT_NOT_NULL(std::strstr(buf, "\"z\":0"));

    TelemetryFormatter::formatJson({true, 40.0f, ParkingZone::CAUTION, 0, 20}, 2, buf, sizeof(buf));
    TEST_ASSERT_NOT_NULL(std::strstr(buf, "\"z\":1"));

    TelemetryFormatter::formatJson({true, 20.0f, ParkingZone::WARNING, 0, 30}, 3, buf, sizeof(buf));
    TEST_ASSERT_NOT_NULL(std::strstr(buf, "\"z\":2"));

    TelemetryFormatter::formatJson({true, 10.0f, ParkingZone::DANGER, 0, 40}, 4, buf, sizeof(buf));
    TEST_ASSERT_NOT_NULL(std::strstr(buf, "\"z\":3"));

    TelemetryFormatter::formatJson({false, -1.0f, ParkingZone::SENSOR_ERROR, 5, 50}, 5, buf, sizeof(buf));
    TEST_ASSERT_NOT_NULL(std::strstr(buf, "\"z\":4"));
}

void test_tf_invalid_measurement_and_no_stale_distance() {
    // Even if a stale distance (25.0) is present in struct when valid==false, it must NOT be emitted.
    const TelemetrySnapshot invalidSnap{false, 25.0f, ParkingZone::CAUTION, 2, 5000};
    char jbuf[128]{};
    uint8_t bbuf[20]{};
    TelemetryFormatter::formatJson(invalidSnap, 7, jbuf, sizeof(jbuf));
    TelemetryFormatter::formatBinary(invalidSnap, 7, bbuf, sizeof(bbuf));

    TEST_ASSERT_NOT_NULL(std::strstr(jbuf, "\"ok\":0"));
    TEST_ASSERT_NOT_NULL(std::strstr(jbuf, "\"d\":null"));
    TEST_ASSERT_EQUAL_UINT8(0x00, bbuf[1]);  // ok=0, err=0
    TEST_ASSERT_EQUAL_UINT8(0xFF, bbuf[4]);  // -1 distance
    TEST_ASSERT_EQUAL_UINT8(0xFF, bbuf[5]);
}

void test_tf_sensor_error_binary_flags() {
    const TelemetrySnapshot errSnap{false, -1.0f, ParkingZone::SENSOR_ERROR, 5, 9000};
    uint8_t bbuf[20]{};
    TelemetryFormatter::formatBinary(errSnap, 9, bbuf, sizeof(bbuf));
    TEST_ASSERT_EQUAL_UINT8(0x02, bbuf[1]);  // ok=0, sensorError=1
    TEST_ASSERT_EQUAL_UINT8(4, bbuf[2]);     // SENSOR_ERROR
    TEST_ASSERT_EQUAL_UINT8(5, bbuf[3]);     // consecutiveErrors=5
}

void test_tf_sequence_increment_and_uptime() {
    TEST_ASSERT_EQUAL_UINT32(1, formatter.nextSequence());
    TEST_ASSERT_EQUAL_UINT32(2, formatter.nextSequence());
    TEST_ASSERT_EQUAL_UINT32(3, formatter.nextSequence());
    TEST_ASSERT_EQUAL_UINT32(3, formatter.currentSequence());

    const TelemetrySnapshot snap{true, 33.3f, ParkingZone::CAUTION, 0, 987654};
    char jbuf[128]{};
    TelemetryFormatter::formatJson(snap, formatter.currentSequence(), jbuf, sizeof(jbuf));
    TEST_ASSERT_NOT_NULL(std::strstr(jbuf, "\"seq\":3"));
    TEST_ASSERT_NOT_NULL(std::strstr(jbuf, "\"ms\":987654"));
}

int main(int argc, char** argv) {
    (void)argc;
    (void)argv;

    UNITY_BEGIN();

    // ParkingZoneEvaluator (16)
    RUN_TEST(test_pze_safe_classification);
    RUN_TEST(test_pze_caution_classification);
    RUN_TEST(test_pze_warning_classification);
    RUN_TEST(test_pze_danger_classification);
    RUN_TEST(test_pze_exact_50cm_boundary);
    RUN_TEST(test_pze_exact_30cm_boundary);
    RUN_TEST(test_pze_exact_15cm_boundary);
    RUN_TEST(test_pze_hysteresis_while_approaching);
    RUN_TEST(test_pze_hysteresis_while_moving_away);
    RUN_TEST(test_pze_jitter_around_50cm_boundary);
    RUN_TEST(test_pze_jitter_around_30cm_boundary);
    RUN_TEST(test_pze_jitter_around_15cm_boundary);
    RUN_TEST(test_pze_direct_transitions_between_distant_zones);
    RUN_TEST(test_pze_invalid_measurement_handling);
    RUN_TEST(test_pze_sensor_error_behavior);
    RUN_TEST(test_pze_recovery_into_appropriate_zone);

    // Sensor Recovery (14)
    RUN_TEST(test_sr_normal_sensor_operation);
    RUN_TEST(test_sr_first_invalid_reading);
    RUN_TEST(test_sr_four_consecutive_invalid_readings);
    RUN_TEST(test_sr_fifth_invalid_reading_enters_sensor_error);
    RUN_TEST(test_sr_first_valid_reading_does_not_recover);
    RUN_TEST(test_sr_second_valid_reading_does_not_recover);
    RUN_TEST(test_sr_third_consecutive_valid_reading_recovers);
    RUN_TEST(test_sr_invalid_reading_during_recovery_resets_counter);
    RUN_TEST(test_sr_three_fresh_valid_readings_required_after_reset);
    RUN_TEST(test_sr_stale_pre_error_measurements_cannot_contaminate_recovery);
    RUN_TEST(test_sr_error_counter_resets_after_successful_recovery);
    RUN_TEST(test_sr_invalid_readings_outside_recovery_do_not_incorrectly_trigger_error);
    RUN_TEST(test_sr_sensor_errors_cannot_be_interpreted_as_safe);
    RUN_TEST(test_sr_recovery_returns_correct_median_distance);

    // TelemetryFormatter (7 test functions covering all 16 requirements)
    RUN_TEST(test_tf_json_serialization);
    RUN_TEST(test_tf_binary_serialization_and_size);
    RUN_TEST(test_tf_protocol_version);
    RUN_TEST(test_tf_zone_serializations);
    RUN_TEST(test_tf_invalid_measurement_and_no_stale_distance);
    RUN_TEST(test_tf_sensor_error_binary_flags);
    RUN_TEST(test_tf_sequence_increment_and_uptime);

    return UNITY_END();
}
