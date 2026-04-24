#ifndef CHANGEPASSWORDPROCESSOR_H
#define CHANGEPASSWORDPROCESSOR_H

#include <QObject>
#include <QWidget>
#include <APICalls/apiprocessor.h>

class ChangePasswordProcessor:public QObject,APIProcessor
{
    Q_OBJECT
    QString jsonKeyMessageStatus = "message";

public:
    ChangePasswordProcessor();
    virtual ~ChangePasswordProcessor(){}

    int m_changePasswordStatus;
    int lastRwquestStatusCode = 0;

    void setChangePasswordStatus(int changePasswordStatus);
    void setLastRequestStatusCode(int status);

    int getChangePasswordStatus();
    int getLastRequestStatusCode();

 signals :
    void dataReady(QString);

public slots:
    void handleAPIResponse(QNetworkReply *reply);

};

#endif // CHANGEPASSWORDPROCESSOR_H


