#ifndef HANDLEMAVLINKRESPONSE_H
#define HANDLEMAVLINKRESPONSE_H
#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include "VehicleManager/CommLink/myserialport.h"
class HandleMavlinkResponse : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QStringList errorMessagesList MEMBER errorMessageList NOTIFY errorMessageListChanged)
    Q_PROPERTY(QString m_errorMessage MEMBER m_ErrorMessageTimestamp NOTIFY errorMessageListChanged)
private:
    static HandleMavlinkResponse *m_instance;
    MySerialPort* m_serialPort;
    QString m_ErrorMessage,m_ErrorMessageTimestamp;
    QString messagetimestamp, messagetimestamp1,formattedTime;
    QByteArray formattedTimeMsg;
    QString lastMsg,lastMsg1,timestamp_String;
    int m_command ;
    int m_result ;
    int m_takeOffCommand = 1;
    int m_takeOffResult = 1;
    int m_landCommand = 1;
    int m_landResult = 1;
    int m_armingCommand = 1;
    int m_armingResult = 1;
    int m_pauseResumeResult = 1;
    int m_rtlResult = 1;
    int m_resumeResult = 1;
    QString originalMessageText = "";
    QString checksumMessage = "";
    bool addNextMeassage = false;
    bool m_motorTestFlag = false;
public:
    QStringList errorMessageList;
    explicit HandleMavlinkResponse(QObject *parent = nullptr);
    Q_INVOKABLE QString getErrorMessage();
    Q_INVOKABLE void clearErrorMessage();
    Q_INVOKABLE void errorMessages();
    Q_INVOKABLE int getCommand();
    Q_INVOKABLE QString getArmingResult();
    Q_INVOKABLE QString getTakeOffResult();
    Q_INVOKABLE QString getLandResult();
    Q_INVOKABLE int getRTLCommandResult();
    static HandleMavlinkResponse *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}
    Q_INVOKABLE void setMotorTestFlag(bool motorFlag);
    Q_INVOKABLE bool getMotorTestFlag();
signals:
       void armingPropertyChanged();
       void takeOffPropertyChanged();
       void landPropertyChanged();
       void flightPlanRecived();
       void preArmError(QString msg);
       void pauseResumePropertyChanged();
       void resumePropertyChanged();
       void rtlPropertyChanged();
       void firmwareUpgradeMsg(QString msg);
       void firmwareChecksum(QString msg);
       void camTrriger();
       void getRTLStatus();
       void optimizeSpraying();
       void errorMessageListChanged();
       void camTriggeredSignal();


private slots:
    void handleStatusTextMessageNew(int severity, QString text);
    void handleMissionCommands(int command, int result);
};
#endif // HANDLEMAVLINKRESPONSE_H
