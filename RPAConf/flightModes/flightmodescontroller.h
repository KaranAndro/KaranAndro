#ifndef FLIGHTMODESCONTROLLER_H
#define FLIGHTMODESCONTROLLER_H

#include <QObject>
#include <qdir.h>
#include <qfile.h>
#include <qdebug.h>
#include <qjsonarray.h>
#include <qjsonobject.h>
#include <qjsonvalue.h>
#include <qjsondocument.h>
#include <qdatetime.h>
#include <QQmlProperty>
#include <QQuickItem>
#include "GCSStyleControl/LocalStrings/localstrings.h"
#include "VehicleManager/CommLink/readdatabase.h"

class FlightModesController : public QObject
{
    Q_OBJECT
    ReadDatabase m_readParameter;

    int m_flightMode1 = 0;
    int m_flightMode2 = 0;
    int m_flightMode3 = 0;
    int m_flightMode4 = 0;
    int m_flightMode5 = 0;
    int m_flightMode6 = 0;
    int m_flightModeChannel = 0;
    int m_simpleMode = 0;
   uint16_t m_rcChannelsPWMValue;

   enum Mode {
          STABILIZE   = 0,   // hold level position
          ACRO        = 1,   // rate control
          ALT_HOLD    = 2,   // AUTO control
          AUTO        = 3,   // AUTO control
          GUIDED      = 4,   // AUTO control
          LOITER      = 5,   // Hold a single location
          RTL         = 6,   // AUTO control
          CIRCLE      = 7,   // AUTO control
          POSITION    = 8,   // Deprecated
          LAND        = 9,   // AUTO control
          OF_LOITER   = 10,  // Deprecated
          DRIFT       = 11,  // Drift 'Car Like' mode
          RESERVED_12 = 12,  // RESERVED FOR FUTURE USE
          SPORT       = 13,
          FLIP        = 14,
          AUTOTUNE    = 15,
          POS_HOLD    = 16, // HYBRID LOITER.
          BRAKE       = 17,
          THROW       = 18,
          AVOID_ADSB  = 19,
          GUIDED_NOGPS= 20,
          SMART_RTL   = 21,  // SMART_RTL returns to home by retracing its steps
          FLOWHOLD    = 22,  // FLOWHOLD holds position with optical flow without rangefinder
          FOLLOW      = 23,  // follow attempts to follow another vehicle or ground station
          ZIGZAG      = 24,  // ZIGZAG mode is able to fly in a zigzag manner with predefined point A and point B
      };

public:
    explicit FlightModesController(QObject *parent = nullptr);

    static FlightModesController *m_instance;

    static FlightModesController *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    Q_INVOKABLE void getAllUpdatedFlightModesFromDatabase();

    Q_INVOKABLE int getFlightMode1() const;
    Q_INVOKABLE void setFlightMode1(const int &value);

    Q_INVOKABLE int getFlightMode2() const;
    Q_INVOKABLE void setFlightMode2(const int &value);

    Q_INVOKABLE int getFlightMode3() const;
    Q_INVOKABLE void setFlightMode3(const int &value);

    Q_INVOKABLE int getFlightMode4() const;
    Q_INVOKABLE void setFlightMode4(const int &value);

    Q_INVOKABLE int getFlightMode5() const;
    Q_INVOKABLE void setFlightMode5(const int &value);

    Q_INVOKABLE int getFlightMode6() const;
    Q_INVOKABLE void setFlightMode6(const int &value);

    Q_INVOKABLE int getFlightModeChannel() const;
    Q_INVOKABLE void setFlightModeChannel(const int &value);

    Q_INVOKABLE int getSimpleMode() const;
    Q_INVOKABLE void setSimpleMode(const int &value);

    Q_INVOKABLE int  getRcChannelPwmValue();
    Q_INVOKABLE void  setRcChannelPWMValue(uint16_t rcChan1, uint16_t rcChan2,uint16_t rcChan3 ,uint16_t rcChan4, uint16_t rcChan5,uint16_t rcChan6, uint16_t rcChan7, uint16_t rcChan8);

    Q_INVOKABLE QStringList getFlightModes();
    Q_INVOKABLE void setFlightMode(const QString& flightMode);
    void setVtolInFwdFlight(bool);

signals:

};

#endif // FLIGHTMODESCONTROLLER_H
