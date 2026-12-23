#include "SensorProcessor.h"

namespace ParkSense {

SensorProcessor::SensorProcessor()
    : sampleBuffer_{},
      bufferIndex_(0),
      validSampleCount_(0),
      consecutiveErrors_(0),
      inErrorState_(false),
      recoveryValidCount_(0) {}

void SensorProcessor::reset() {
    resetFilter();
    consecutiveErrors_ = 0;
    inErrorState_ = false;
    recoveryValidCount_ = 0;
}

void SensorProcessor::resetFilter() {
    bufferIndex_ = 0;
    validSampleCount_ = 0;
    for (uint8_t i = 0; i < Config::Filtering::MEDIAN_SAMPLE_COUNT; ++i) {
        sampleBuffer_[i] = 0.0f;
    }
}

bool SensorProcessor::isValidRange(float distanceCm) {
    return (distanceCm > Config::Sensor::INVALID_DISTANCE_CM) &&
           (distanceCm >= Config::Sensor::MIN_VALID_DISTANCE_CM) &&
           (distanceCm <= Config::Sensor::MAX_VALID_DISTANCE_CM);
}

void SensorProcessor::pushValidSample(float distanceCm) {
    sampleBuffer_[bufferIndex_] = distanceCm;
    bufferIndex_ = static_cast<uint8_t>((bufferIndex_ + 1) % Config::Filtering::MEDIAN_SAMPLE_COUNT);
    if (validSampleCount_ < Config::Filtering::MEDIAN_SAMPLE_COUNT) {
        ++validSampleCount_;
    }
}

float SensorProcessor::computeMedian() const {
    if (validSampleCount_ == 0) {
        return Config::Sensor::INVALID_DISTANCE_CM;
    }

    float sorted[Config::Filtering::MEDIAN_SAMPLE_COUNT];
    for (uint8_t i = 0; i < validSampleCount_; ++i) {
        sorted[i] = sampleBuffer_[i];
    }

    for (uint8_t i = 1; i < validSampleCount_; ++i) {
        const float key = sorted[i];
        int8_t j = static_cast<int8_t>(i) - 1;
        while (j >= 0 && sorted[j] > key) {
            sorted[j + 1] = sorted[j];
            --j;
        }
        sorted[j + 1] = key;
    }

    return sorted[validSampleCount_ / 2];
}

SensorMeasurement SensorProcessor::processSample(float rawDistanceCm) {
    SensorMeasurement result{};

    if (!isValidRange(rawDistanceCm)) {
        if (consecutiveErrors_ < 255) {
            ++consecutiveErrors_;
        }

        if (inErrorState_) {
            // Invalid reading during recovery: reset recovery counter and discard partial samples.
            recoveryValidCount_ = 0;
            resetFilter();
        } else if (consecutiveErrors_ >= Config::Sensor::MAX_CONSECUTIVE_ERRORS) {
            inErrorState_ = true;
            recoveryValidCount_ = 0;
            resetFilter();
        }

        result.valid = false;
        result.distanceCm = Config::Sensor::INVALID_DISTANCE_CM;
        result.rawDistanceCm = Config::Sensor::INVALID_DISTANCE_CM;
        result.sensorError = inErrorState_;
        result.consecutiveErrors = consecutiveErrors_;
        return result;
    }

    pushValidSample(rawDistanceCm);

    if (inErrorState_) {
        if (recoveryValidCount_ < 255) {
            ++recoveryValidCount_;
        }

        if (recoveryValidCount_ < Config::Sensor::MIN_RECOVERY_SAMPLES) {
            result.valid = false;
            result.distanceCm = Config::Sensor::INVALID_DISTANCE_CM;
            result.rawDistanceCm = Config::Sensor::INVALID_DISTANCE_CM;
            result.sensorError = true;
            result.consecutiveErrors = consecutiveErrors_;
            return result;
        }

        inErrorState_ = false;
        recoveryValidCount_ = 0;
    }

    consecutiveErrors_ = 0;
    result.valid = true;
    result.rawDistanceCm = rawDistanceCm;
    result.distanceCm = computeMedian();
    result.sensorError = false;
    result.consecutiveErrors = 0;
    return result;
}

}  // namespace ParkSense
