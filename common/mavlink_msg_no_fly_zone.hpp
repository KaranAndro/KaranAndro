// MESSAGE NO_FLY_ZONE support class

#pragma once

namespace mavlink {
namespace common {
namespace msg {

/**
 * @brief NO_FLY_ZONE message
 *
 * Sent from autopilot to simulation. Hardware in the loop control outputs (replacement for HIL_CONTROLS)
 */
struct NO_FLY_ZONE : mavlink::Message {
    static constexpr msgid_t MSG_ID = 94;
    static constexpr size_t LENGTH = 209;
    static constexpr size_t MIN_LENGTH = 209;
    static constexpr uint8_t CRC_EXTRA = 84;
    static constexpr auto NAME = "NO_FLY_ZONE";


    uint64_t time_usec; /*< [us] Timestamp (UNIX Epoch time or time since system boot). The receiving end can infer timestamp format (since 1.1.1970 or since system boot) by checking for the magnitude of the number. */
    uint8_t id; /*<   No fly zone circle id. */
    uint8_t area_type; /*<  Which type of area circle/polygon */
    uint8_t zone_type; /*<  Which zone? yellow/red */
    std::array<double, 12> lat; /*<  Latitude of centre of circle or Latitude array of polygon. */
    std::array<double, 12> lng; /*<  Longitude of centre of circle or longitude array of polygon. */
    uint32_t radius_cm; /*<  Radius of circle. */
    uint16_t alt_max; /*<  Maximum altitude flying allowed */


    inline std::string get_name(void) const override
    {
            return NAME;
    }

    inline Info get_message_info(void) const override
    {
            return { MSG_ID, LENGTH, MIN_LENGTH, CRC_EXTRA };
    }

    inline std::string to_yaml(void) const override
    {
        std::stringstream ss;

        ss << NAME << ":" << std::endl;
        ss << "  time_usec: " << time_usec << std::endl;
        ss << "  id: " << +id << std::endl;
        ss << "  area_type: " << +area_type << std::endl;
        ss << "  zone_type: " << +zone_type << std::endl;
        ss << "  lat: [" << to_string(lat) << "]" << std::endl;
        ss << "  lng: [" << to_string(lng) << "]" << std::endl;
        ss << "  radius_cm: " << radius_cm << std::endl;
        ss << "  alt_max: " << alt_max << std::endl;

        return ss.str();
    }

    inline void serialize(mavlink::MsgMap &map) const override
    {
        map.reset(MSG_ID, LENGTH);

        map << time_usec;                     // offset: 0
        map << lat;                           // offset: 8
        map << lng;                           // offset: 104
        map << radius_cm;                     // offset: 200
        map << alt_max;                       // offset: 204
        map << id;                            // offset: 206
        map << area_type;                     // offset: 207
        map << zone_type;                     // offset: 208
    }

    inline void deserialize(mavlink::MsgMap &map) override
    {
        map >> time_usec;                     // offset: 0
        map >> lat;                           // offset: 8
        map >> lng;                           // offset: 104
        map >> radius_cm;                     // offset: 200
        map >> alt_max;                       // offset: 204
        map >> id;                            // offset: 206
        map >> area_type;                     // offset: 207
        map >> zone_type;                     // offset: 208
    }
};

} // namespace msg
} // namespace common
} // namespace mavlink
