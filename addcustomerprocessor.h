#ifndef ADDCUSTOMERPROCESSOR_H
#define ADDCUSTOMERPROCESSOR_H

#include <QObject>
#include <QWidget>
#include <APICalls/apiprocessor.h>

class addCustomerProcessor:public QObject,APIProcessor
{
    Q_OBJECT
    QString jsonKeyMessageStatus = "message";

public:
    QString m_addCustomerStatus;
    int lastRwquestStatusCode = 0;

    addCustomerProcessor();
    virtual ~addCustomerProcessor(){}

    void setAddCustomerStatus(QString addCustomerStatus);
    void setLastRequestStatusCode(int status);

    QString getAddCustomerStatus();
    int getLastRequestStatusCode();

 signals :
    void dataReady(QString);

public slots:
    void handleAPIResponse(QNetworkReply *reply);
};

#endif // ADDCUSTOMERPROCESSOR_H
