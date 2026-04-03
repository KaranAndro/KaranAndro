// #include <Mavlink/mavlink_helpers.h>
#include <stdint.h>
#include <Mavlink/protocol.h>
#pragma once
// MESSAGE NO_FLY_ZONE_CIRCLE PACKING

#define MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE 94


typedef struct __mavlink_no_fly_zone_circle_t {
 uint64_t time_usec; /*< [us] Timestamp (UNIX Epoch time or time since system boot). The receiving end can infer timestamp format (since 1.1.1970 or since system boot) by checking for the magnitude of the number.*/
 double lat; /*<  Latitude of centre of circle.*/
 double lng; /*<  Longitude of centre of circle.*/
 float id; /*< [int]  No fly zone circle id.*/
 uint16_t radius_cm; /*<  Radius of circle.*/
 uint16_t alt_max; /*<  Maximum altitude flying allowed*/
 uint8_t zone_type; /*<  Maximum altitude flying allowed*/
} mavlink_no_fly_zone_circle_t;

#define MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN 33
#define MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_MIN_LEN 33
#define MAVLINK_MSG_ID_94_LEN 33
#define MAVLINK_MSG_ID_94_MIN_LEN 33

#define MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_CRC 114
#define MAVLINK_MSG_ID_94_CRC 114



#if MAVLINK_COMMAND_24BIT
#define MAVLINK_MESSAGE_INFO_NO_FLY_ZONE_CIRCLE { \
    94, \
    "NO_FLY_ZONE_CIRCLE", \
    7, \
    {  { "time_usec", NULL, MAVLINK_TYPE_UINT64_T, 0, 0, offsetof(mavlink_no_fly_zone_circle_t, time_usec) }, \
         { "id", NULL, MAVLINK_TYPE_FLOAT, 0, 24, offsetof(mavlink_no_fly_zone_circle_t, id) }, \
         { "lat", NULL, MAVLINK_TYPE_DOUBLE, 0, 8, offsetof(mavlink_no_fly_zone_circle_t, lat) }, \
         { "lng", NULL, MAVLINK_TYPE_DOUBLE, 0, 16, offsetof(mavlink_no_fly_zone_circle_t, lng) }, \
         { "radius_cm", NULL, MAVLINK_TYPE_UINT16_T, 0, 28, offsetof(mavlink_no_fly_zone_circle_t, radius_cm) }, \
         { "alt_max", NULL, MAVLINK_TYPE_UINT16_T, 0, 30, offsetof(mavlink_no_fly_zone_circle_t, alt_max) }, \
         { "zone_type", NULL, MAVLINK_TYPE_UINT8_T, 0, 32, offsetof(mavlink_no_fly_zone_circle_t, zone_type) }, \
         } \
}
#else
#define MAVLINK_MESSAGE_INFO_NO_FLY_ZONE_CIRCLE { \
    "NO_FLY_ZONE_CIRCLE", \
    7, \
    {  { "time_usec", NULL, MAVLINK_TYPE_UINT64_T, 0, 0, offsetof(mavlink_no_fly_zone_circle_t, time_usec) }, \
         { "id", NULL, MAVLINK_TYPE_FLOAT, 0, 24, offsetof(mavlink_no_fly_zone_circle_t, id) }, \
         { "lat", NULL, MAVLINK_TYPE_DOUBLE, 0, 8, offsetof(mavlink_no_fly_zone_circle_t, lat) }, \
         { "lng", NULL, MAVLINK_TYPE_DOUBLE, 0, 16, offsetof(mavlink_no_fly_zone_circle_t, lng) }, \
         { "radius_cm", NULL, MAVLINK_TYPE_UINT16_T, 0, 28, offsetof(mavlink_no_fly_zone_circle_t, radius_cm) }, \
         { "alt_max", NULL, MAVLINK_TYPE_UINT16_T, 0, 30, offsetof(mavlink_no_fly_zone_circle_t, alt_max) }, \
         { "zone_type", NULL, MAVLINK_TYPE_UINT8_T, 0, 32, offsetof(mavlink_no_fly_zone_circle_t, zone_type) }, \
         } \
}
#endif

/**
 * @brief Pack a no_fly_zone_circle message
 * @param system_id ID of this system
 * @param component_id ID of this component (e.g. 200 for IMU)
 * @param msg The MAVLink message to compress the data into
 *
 * @param time_usec [us] Timestamp (UNIX Epoch time or time since system boot). The receiving end can infer timestamp format (since 1.1.1970 or since system boot) by checking for the magnitude of the number.
 * @param id [int]  No fly zone circle id.
 * @param lat  Latitude of centre of circle.
 * @param lng  Longitude of centre of circle.
 * @param radius_cm  Radius of circle.
 * @param alt_max  Maximum altitude flying allowed
 * @param zone_type  Maximum altitude flying allowed
 * @return length of the message in bytes (excluding serial stream start sign)
 */
static inline uint16_t mavlink_msg_no_fly_zone_circle_pack(uint8_t system_id, uint8_t component_id, mavlink_message_t* msg,
                               uint64_t time_usec, float id, double lat, double lng, uint16_t radius_cm, uint16_t alt_max, uint8_t zone_type)
{
#if MAVLINK_NEED_BYTE_SWAP || !MAVLINK_ALIGNED_FIELDS
    char buf[MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN];
    _mav_put_uint64_t(buf, 0, time_usec);
    _mav_put_double(buf, 8, lat);
    _mav_put_double(buf, 16, lng);
    _mav_put_float(buf, 24, id);
    _mav_put_uint16_t(buf, 28, radius_cm);
    _mav_put_uint16_t(buf, 30, alt_max);
    _mav_put_uint8_t(buf, 32, zone_type);

        memcpy(_MAV_PAYLOAD_NON_CONST(msg), buf, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN);
#else
    mavlink_no_fly_zone_circle_t packet;
    packet.time_usec = time_usec;
    packet.lat = lat;
    packet.lng = lng;
    packet.id = id;
    packet.radius_cm = radius_cm;
    packet.alt_max = alt_max;
    packet.zone_type = zone_type;

        memcpy(_MAV_PAYLOAD_NON_CONST(msg), &packet, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN);
#endif

    msg->msgid = MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE;
    return mavlink_finalize_message(msg, system_id, component_id, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_MIN_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_CRC);
}

/**
 * @brief Pack a no_fly_zone_circle message on a channel
 * @param system_id ID of this system
 * @param component_id ID of this component (e.g. 200 for IMU)
 * @param chan The MAVLink channel this message will be sent over
 * @param msg The MAVLink message to compress the data into
 * @param time_usec [us] Timestamp (UNIX Epoch time or time since system boot). The receiving end can infer timestamp format (since 1.1.1970 or since system boot) by checking for the magnitude of the number.
 * @param id [int]  No fly zone circle id.
 * @param lat  Latitude of centre of circle.
 * @param lng  Longitude of centre of circle.
 * @param radius_cm  Radius of circle.
 * @param alt_max  Maximum altitude flying allowed
 * @param zone_type  Maximum altitude flying allowed
 * @return length of the message in bytes (excluding serial stream start sign)
 */
static inline uint16_t mavlink_msg_no_fly_zone_circle_pack_chan(uint8_t system_id, uint8_t component_id, uint8_t chan,
                               mavlink_message_t* msg,
                                   uint64_t time_usec,float id,double lat,double lng,uint16_t radius_cm,uint16_t alt_max,uint8_t zone_type)
{
#if MAVLINK_NEED_BYTE_SWAP || !MAVLINK_ALIGNED_FIELDS
    char buf[MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN];
    _mav_put_uint64_t(buf, 0, time_usec);
    _mav_put_double(buf, 8, lat);
    _mav_put_double(buf, 16, lng);
    _mav_put_float(buf, 24, id);
    _mav_put_uint16_t(buf, 28, radius_cm);
    _mav_put_uint16_t(buf, 30, alt_max);
    _mav_put_uint8_t(buf, 32, zone_type);

        memcpy(_MAV_PAYLOAD_NON_CONST(msg), buf, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN);
#else
    mavlink_no_fly_zone_circle_t packet;
    packet.time_usec = time_usec;
    packet.lat = lat;
    packet.lng = lng;
    packet.id = id;
    packet.radius_cm = radius_cm;
    packet.alt_max = alt_max;
    packet.zone_type = zone_type;

        memcpy(_MAV_PAYLOAD_NON_CONST(msg), &packet, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN);
#endif

    msg->msgid = MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE;
    return mavlink_finalize_message_chan(msg, system_id, component_id, chan, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_MIN_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_CRC);
}

/**
 * @brief Encode a no_fly_zone_circle struct
 *
 * @param system_id ID of this system
 * @param component_id ID of this component (e.g. 200 for IMU)
 * @param msg The MAVLink message to compress the data into
 * @param no_fly_zone_circle C-struct to read the message contents from
 */
static inline uint16_t mavlink_msg_no_fly_zone_circle_encode(uint8_t system_id, uint8_t component_id, mavlink_message_t* msg, const mavlink_no_fly_zone_circle_t* no_fly_zone_circle)
{
    return mavlink_msg_no_fly_zone_circle_pack(system_id, component_id, msg, no_fly_zone_circle->time_usec, no_fly_zone_circle->id, no_fly_zone_circle->lat, no_fly_zone_circle->lng, no_fly_zone_circle->radius_cm, no_fly_zone_circle->alt_max, no_fly_zone_circle->zone_type);
}

/**
 * @brief Encode a no_fly_zone_circle struct on a channel
 *
 * @param system_id ID of this system
 * @param component_id ID of this component (e.g. 200 for IMU)
 * @param chan The MAVLink channel this message will be sent over
 * @param msg The MAVLink message to compress the data into
 * @param no_fly_zone_circle C-struct to read the message contents from
 */
static inline uint16_t mavlink_msg_no_fly_zone_circle_encode_chan(uint8_t system_id, uint8_t component_id, uint8_t chan, mavlink_message_t* msg, const mavlink_no_fly_zone_circle_t* no_fly_zone_circle)
{
    return mavlink_msg_no_fly_zone_circle_pack_chan(system_id, component_id, chan, msg, no_fly_zone_circle->time_usec, no_fly_zone_circle->id, no_fly_zone_circle->lat, no_fly_zone_circle->lng, no_fly_zone_circle->radius_cm, no_fly_zone_circle->alt_max, no_fly_zone_circle->zone_type);
}

/**
 * @brief Send a no_fly_zone_circle message
 * @param chan MAVLink channel to send the message
 *
 * @param time_usec [us] Timestamp (UNIX Epoch time or time since system boot). The receiving end can infer timestamp format (since 1.1.1970 or since system boot) by checking for the magnitude of the number.
 * @param id [int]  No fly zone circle id.
 * @param lat  Latitude of centre of circle.
 * @param lng  Longitude of centre of circle.
 * @param radius_cm  Radius of circle.
 * @param alt_max  Maximum altitude flying allowed
 * @param zone_type  Maximum altitude flying allowed
 */
#ifdef MAVLINK_USE_CONVENIENCE_FUNCTIONS

static inline void mavlink_msg_no_fly_zone_circle_send(mavlink_channel_t chan, uint64_t time_usec, float id, double lat, double lng, uint16_t radius_cm, uint16_t alt_max, uint8_t zone_type)
{
#if MAVLINK_NEED_BYTE_SWAP || !MAVLINK_ALIGNED_FIELDS
    char buf[MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN];
    _mav_put_uint64_t(buf, 0, time_usec);
    _mav_put_double(buf, 8, lat);
    _mav_put_double(buf, 16, lng);
    _mav_put_float(buf, 24, id);
    _mav_put_uint16_t(buf, 28, radius_cm);
    _mav_put_uint16_t(buf, 30, alt_max);
    _mav_put_uint8_t(buf, 32, zone_type);

    _mav_finalize_message_chan_send(chan, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE, buf, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_MIN_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_CRC);
#else
    mavlink_no_fly_zone_circle_t packet;
    packet.time_usec = time_usec;
    packet.lat = lat;
    packet.lng = lng;
    packet.id = id;
    packet.radius_cm = radius_cm;
    packet.alt_max = alt_max;
    packet.zone_type = zone_type;

    _mav_finalize_message_chan_send(chan, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE, (const char *)&packet, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_MIN_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_CRC);
#endif
}

/**
 * @brief Send a no_fly_zone_circle message
 * @param chan MAVLink channel to send the message
 * @param struct The MAVLink struct to serialize
 */
static inline void mavlink_msg_no_fly_zone_circle_send_struct(mavlink_channel_t chan, const mavlink_no_fly_zone_circle_t* no_fly_zone_circle)
{
#if MAVLINK_NEED_BYTE_SWAP || !MAVLINK_ALIGNED_FIELDS
    mavlink_msg_no_fly_zone_circle_send(chan, no_fly_zone_circle->time_usec, no_fly_zone_circle->id, no_fly_zone_circle->lat, no_fly_zone_circle->lng, no_fly_zone_circle->radius_cm, no_fly_zone_circle->alt_max, no_fly_zone_circle->zone_type);
#else
    _mav_finalize_message_chan_send(chan, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE, (const char *)no_fly_zone_circle, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_MIN_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_CRC);
#endif
}

#if MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN <= MAVLINK_MAX_PAYLOAD_LEN
/*
  This variant of _send() can be used to save stack space by re-using
  memory from the receive buffer.  The caller provides a
  mavlink_message_t which is the size of a full mavlink message. This
  is usually the receive buffer for the channel, and allows a reply to an
  incoming message with minimum stack space usage.
 */
static inline void mavlink_msg_no_fly_zone_circle_send_buf(mavlink_message_t *msgbuf, mavlink_channel_t chan,  uint64_t time_usec, float id, double lat, double lng, uint16_t radius_cm, uint16_t alt_max, uint8_t zone_type)
{
#if MAVLINK_NEED_BYTE_SWAP || !MAVLINK_ALIGNED_FIELDS
    char *buf = (char *)msgbuf;
    _mav_put_uint64_t(buf, 0, time_usec);
    _mav_put_double(buf, 8, lat);
    _mav_put_double(buf, 16, lng);
    _mav_put_float(buf, 24, id);
    _mav_put_uint16_t(buf, 28, radius_cm);
    _mav_put_uint16_t(buf, 30, alt_max);
    _mav_put_uint8_t(buf, 32, zone_type);

    _mav_finalize_message_chan_send(chan, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE, buf, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_MIN_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_CRC);
#else
    mavlink_no_fly_zone_circle_t *packet = (mavlink_no_fly_zone_circle_t *)msgbuf;
    packet->time_usec = time_usec;
    packet->lat = lat;
    packet->lng = lng;
    packet->id = id;
    packet->radius_cm = radius_cm;
    packet->alt_max = alt_max;
    packet->zone_type = zone_type;

    _mav_finalize_message_chan_send(chan, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE, (const char *)packet, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_MIN_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_CRC);
#endif
}
#endif

#endif

// MESSAGE NO_FLY_ZONE_CIRCLE UNPACKING


/**
 * @brief Get field time_usec from no_fly_zone_circle message
 *
 * @return [us] Timestamp (UNIX Epoch time or time since system boot). The receiving end can infer timestamp format (since 1.1.1970 or since system boot) by checking for the magnitude of the number.
 */
static inline uint64_t mavlink_msg_no_fly_zone_circle_get_time_usec(const mavlink_message_t* msg)
{
    return _MAV_RETURN_uint64_t(msg,  0);
}

/**
 * @brief Get field id from no_fly_zone_circle message
 *
 * @return [int]  No fly zone circle id.
 */
static inline float mavlink_msg_no_fly_zone_circle_get_id(const mavlink_message_t* msg)
{
    return _MAV_RETURN_float(msg,  24);
}

/**
 * @brief Get field lat from no_fly_zone_circle message
 *
 * @return  Latitude of centre of circle.
 */
static inline double mavlink_msg_no_fly_zone_circle_get_lat(const mavlink_message_t* msg)
{
    return _MAV_RETURN_double(msg,  8);
}

/**
 * @brief Get field lng from no_fly_zone_circle message
 *
 * @return  Longitude of centre of circle.
 */
static inline double mavlink_msg_no_fly_zone_circle_get_lng(const mavlink_message_t* msg)
{
    return _MAV_RETURN_double(msg,  16);
}

/**
 * @brief Get field radius_cm from no_fly_zone_circle message
 *
 * @return  Radius of circle.
 */
static inline uint16_t mavlink_msg_no_fly_zone_circle_get_radius_cm(const mavlink_message_t* msg)
{
    return _MAV_RETURN_uint16_t(msg,  28);
}

/**
 * @brief Get field alt_max from no_fly_zone_circle message
 *
 * @return  Maximum altitude flying allowed
 */
static inline uint16_t mavlink_msg_no_fly_zone_circle_get_alt_max(const mavlink_message_t* msg)
{
    return _MAV_RETURN_uint16_t(msg,  30);
}

/**
 * @brief Get field zone_type from no_fly_zone_circle message
 *
 * @return  Maximum altitude flying allowed
 */
static inline uint8_t mavlink_msg_no_fly_zone_circle_get_zone_type(const mavlink_message_t* msg)
{
    return _MAV_RETURN_uint8_t(msg,  32);
}

/**
 * @brief Decode a no_fly_zone_circle message into a struct
 *
 * @param msg The message to decode
 * @param no_fly_zone_circle C-struct to decode the message contents into
 */
static inline void mavlink_msg_no_fly_zone_circle_decode(const mavlink_message_t* msg, mavlink_no_fly_zone_circle_t* no_fly_zone_circle)
{
#if MAVLINK_NEED_BYTE_SWAP || !MAVLINK_ALIGNED_FIELDS
    no_fly_zone_circle->time_usec = mavlink_msg_no_fly_zone_circle_get_time_usec(msg);
    no_fly_zone_circle->lat = mavlink_msg_no_fly_zone_circle_get_lat(msg);
    no_fly_zone_circle->lng = mavlink_msg_no_fly_zone_circle_get_lng(msg);
    no_fly_zone_circle->id = mavlink_msg_no_fly_zone_circle_get_id(msg);
    no_fly_zone_circle->radius_cm = mavlink_msg_no_fly_zone_circle_get_radius_cm(msg);
    no_fly_zone_circle->alt_max = mavlink_msg_no_fly_zone_circle_get_alt_max(msg);
    no_fly_zone_circle->zone_type = mavlink_msg_no_fly_zone_circle_get_zone_type(msg);
#else
        uint8_t len = msg->len < MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN? msg->len : MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN;
        memset(no_fly_zone_circle, 0, MAVLINK_MSG_ID_NO_FLY_ZONE_CIRCLE_LEN);
    memcpy(no_fly_zone_circle, _MAV_PAYLOAD(msg), len);
#endif
}
