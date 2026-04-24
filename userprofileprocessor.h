#ifndef USERPROFILEPROCESSOR_H
#define USERPROFILEPROCESSOR_H

#include <QObject>
#include <QWidget>
#include "APICalls/apiprocessor.h"

class UserProfileProcessor:public QObject,APIProcessor
{
    Q_OBJECT
public:
    UserProfileProcessor();
    virtual ~UserProfileProcessor(){}

//    int m_listModelStatus = 0;
    int lastRwquestStatusCode = 0;

//    QStringList m_modelName;

    QString m_firstName;
    QString m_lastName;
    QString m_phoneNumber;
    QString m_emailId;
    QString m_companyName;
    void setLastRequestStatusCode(int status);
    int getLastRequestStatusCode();

    //QStringList getListModel();

 signals :
    void dataReady(QString);

public slots:
    void handleAPIResponse(QNetworkReply *reply);
};

#endif // USERPROFILEPROCESSOR_H
