#ifndef UPLOADLOGFILEPROCESSOR_H
#define UPLOADLOGFILEPROCESSOR_H
#include <QObject>
#include <QWidget>
#include "apiprocessor.h"

class uploadLogFileProcessor:public QObject,APIProcessor
{
    Q_OBJECT
    int lastRequestStatusCode = 0;
public:
    uploadLogFileProcessor();    

    void setLastRequestStatusCode(int recv_lastRwquestStatusCode);

    int getLastRequestStatusCode();

signals:
    void dataReady(QString);

public slots:
    void handleAPIResponse(QNetworkReply *reply);
};

#endif // UPLOADLOGFILEPROCESSOR_H
