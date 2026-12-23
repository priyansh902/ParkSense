#include <Arduino.h>
#include <unity.h>

#include "AlertController.h"
#include "ParkingZoneEvaluator.h"
#include "config.h"

using ParkSense::AlertController;
using ParkSense::ParkingZone;
using ParkSense::ParkingZoneEvaluator;

namespace {
ParkingZoneEvaluator evaluator;
}

void setUp() {
    evaluator.reset();
}

void tearDown() {}

void test_safe_to_caution_transition() {
    TEST_ASSERT_EQUAL(ParkingZone::SAFE, evaluator.evaluate(true, 60.0f, false));
    TEST_ASSERT_EQUAL(ParkingZone::CAUTION, evaluator.evaluate(true, 50.0f, false));
}

void test_caution_to_warning_transition() {
    evaluator.evaluate(true, 45.0f, false);
    TEST_ASSERT_EQUAL(ParkingZone::WARNING, evaluator.evaluate(true, 30.0f, false));
}

void test_warning_to_danger_transition() {
    evaluator.evaluate(true, 25.0f, false);
    TEST_ASSERT_EQUAL(ParkingZone::DANGER, evaluator.evaluate(true, 15.0f, false));
}

void test_reverse_transitions_with_hysteresis() {
    evaluator.evaluate(true, 10.0f, false);
    TEST_ASSERT_EQUAL(ParkingZone::DANGER, evaluator.currentZone());

    // Must exceed 15 + 2 = 17 cm to exit DANGER
    TEST_ASSERT_EQUAL(ParkingZone::DANGER, evaluator.evaluate(true, 16.5f, false));
    TEST_ASSERT_EQUAL(ParkingZone::WARNING, evaluator.evaluate(true, 17.5f, false));

    // Must exceed 30 + 2 = 32 cm to exit WARNING
    TEST_ASSERT_EQUAL(ParkingZone::WARNING, evaluator.evaluate(true, 31.5f, false));
    TEST_ASSERT_EQUAL(ParkingZone::CAUTION, evaluator.evaluate(true, 32.5f, false));

    // Must exceed 50 + 2 = 52 cm to exit CAUTION
    TEST_ASSERT_EQUAL(ParkingZone::CAUTION, evaluator.evaluate(true, 51.5f, false));
    TEST_ASSERT_EQUAL(ParkingZone::SAFE, evaluator.evaluate(true, 52.5f, false));
}

void test_boundary_jitter_around_thresholds() {
    // Jitter around 50 cm
    TEST_ASSERT_EQUAL(ParkingZone::CAUTION, evaluator.evaluate(true, 49.5f, false));
    TEST_ASSERT_EQUAL(ParkingZone::CAUTION, evaluator.evaluate(true, 51.0f, false));
    TEST_ASSERT_EQUAL(ParkingZone::CAUTION, evaluator.evaluate(true, 49.8f, false));

    // Jitter around 30 cm
    TEST_ASSERT_EQUAL(ParkingZone::WARNING, evaluator.evaluate(true, 29.8f, false));
    TEST_ASSERT_EQUAL(ParkingZone::WARNING, evaluator.evaluate(true, 31.2f, false));
    TEST_ASSERT_EQUAL(ParkingZone::WARNING, evaluator.evaluate(true, 29.5f, false));

    // Jitter around 15 cm
    TEST_ASSERT_EQUAL(ParkingZone::DANGER, evaluator.evaluate(true, 14.9f, false));
    TEST_ASSERT_EQUAL(ParkingZone::DANGER, evaluator.evaluate(true, 16.8f, false));
    TEST_ASSERT_EQUAL(ParkingZone::DANGER, evaluator.evaluate(true, 14.5f, false));
}

void test_sensor_timeout_and_consecutive_error_handling() {
    evaluator.evaluate(true, 25.0f, false);
    TEST_ASSERT_EQUAL(ParkingZone::WARNING, evaluator.currentZone());

    // Transient invalid reading (not yet sensorError) preserves current zone
    TEST_ASSERT_EQUAL(ParkingZone::WARNING, evaluator.evaluate(false, -1.0f, false));

    // Confirmed sensor error overrides any normal zone
    TEST_ASSERT_EQUAL(ParkingZone::SENSOR_ERROR, evaluator.evaluate(false, -1.0f, true));
}

void test_recovery_from_sensor_error() {
    evaluator.evaluate(false, -1.0f, true);
    TEST_ASSERT_EQUAL(ParkingZone::SENSOR_ERROR, evaluator.currentZone());

    TEST_ASSERT_EQUAL(ParkingZone::CAUTION, evaluator.evaluate(true, 40.0f, false));
}

void test_alert_controller_transitions_and_clamping() {
    AlertController alerts;
    alerts.begin();

    alerts.update(ParkingZone::SAFE, 80.0f, 100);
    TEST_ASSERT_EQUAL_UINT8(0, alerts.currentLedDuty());
    TEST_ASSERT_FALSE(alerts.isBuzzerActive());

    alerts.update(ParkingZone::CAUTION, 40.0f, 200);
    TEST_ASSERT_EQUAL_UINT8(0, alerts.currentLedDuty());
    TEST_ASSERT_TRUE(alerts.isBuzzerActive());

    alerts.update(ParkingZone::WARNING, 31.0f, 300);  // In hysteresis band > 30 cm
    TEST_ASSERT_EQUAL_UINT8(ParkSense::Config::Actuators::LED_DUTY_MIN_WARNING,
                            alerts.currentLedDuty());
    TEST_ASSERT_TRUE(alerts.isBuzzerActive());

    alerts.update(ParkingZone::DANGER, 10.0f, 400);
    TEST_ASSERT_EQUAL_UINT8(ParkSense::Config::Actuators::LED_DUTY_MAX, alerts.currentLedDuty());
    TEST_ASSERT_TRUE(alerts.isBuzzerActive());

    alerts.update(ParkingZone::SENSOR_ERROR, -1.0f, 500);
    TEST_ASSERT_EQUAL_UINT8(ParkSense::Config::Actuators::LED_DUTY_MAX, alerts.currentLedDuty());
    TEST_ASSERT_TRUE(alerts.isBuzzerActive());

    alerts.update(ParkingZone::SENSOR_ERROR, -1.0f, 1500);
    TEST_ASSERT_EQUAL_UINT8(0, alerts.currentLedDuty());
    TEST_ASSERT_FALSE(alerts.isBuzzerActive());
}

void setup() {
    UNITY_BEGIN();
    RUN_TEST(test_safe_to_caution_transition);
    RUN_TEST(test_caution_to_warning_transition);
    RUN_TEST(test_warning_to_danger_transition);
    RUN_TEST(test_reverse_transitions_with_hysteresis);
    RUN_TEST(test_boundary_jitter_around_thresholds);
    RUN_TEST(test_sensor_timeout_and_consecutive_error_handling);
    RUN_TEST(test_recovery_from_sensor_error);
    RUN_TEST(test_alert_controller_transitions_and_clamping);
    UNITY_END();
}

void loop() {}
