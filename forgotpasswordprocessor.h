#ifndef FORGOTPASSWORDPROCESSOR_H
#define FORGOTPASSWORDPROCESSOR_H

#include <QObject>
#include <QWidget>
#include <APICalls/apiprocessor.h>

class ForgotPasswordProcessor:public QObject,APIProcessor
{
    Q_OBJECT
    QString jsonKeyMessageStatus = "message";

public:
    QString m_forgotPasswordStatus;
    int lastRwquestStatusCode = 0;

    ForgotPasswordProcessor();
    virtual ~ForgotPasswordProcessor(){}

    void setForgotPasswordStatus(QString addCustomerStatus);
    void setLastRequestStatusCode(int status);

    QString getForgotPasswordStatus();
    int getLastRequestStatusCode();

 signals :
    void dataReady(QString);

public slots:
    void handleAPIResponse(QNetworkReply *reply);
};

#endif // FORGOTPASSWORDPROCESSOR_H
