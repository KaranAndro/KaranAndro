#include "userprofileprocessor.h"

UserProfileProcessor::UserProfileProcessor()
{

}




void UserProfileProcessor::setLastRequestStatusCode(int r_status)
{
    lastRwquestStatusCode = r_status;
}

int UserProfileProcessor::getLastRequestStatusCode()
{
    return lastRwquestStatusCode;
}

void UserProfileProcessor::handleAPIResponse(QNetworkReply *reply)
{
    //get data in Qbyte array
    QByteArray bytes = reply->readAll();
    QString str = QString::fromUtf8(bytes.data(), bytes.size());
    qDebug() << "Bytes :" << bytes;
    qDebug() << "String :" << str;
    QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8());
    QJsonObject jsonObject = jsonResponse.object();


    m_emailId = jsonObject.value("user").toObject().value("username").toString();
    m_firstName = jsonObject.value("user").toObject().value("first_name").toString();
    m_lastName = jsonObject.value("user").toObject().value("last_name").toString();
    m_phoneNumber = jsonObject.value("user").toObject().value("phone").toString();
    m_companyName = jsonObject.value("user").toObject().value("organization_name").toString();

    qDebug() << "email :" << m_emailId;
    qDebug() << "first name :" << m_firstName;
    qDebug() << "last name :" << m_lastName;
    qDebug() << "phone no :" << m_phoneNumber;
    qDebug() << "company name :" << m_companyName;

    setLastRequestStatusCode( reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt());
    qDebug() << QVariant(getLastRequestStatusCode()).toString();

    if(getLastRequestStatusCode() == 302)
    {
        return;
    }
    emit dataReady("userProfileProcessor");
    qDebug() << "From USER PROFILE API PROCESSOR";
}


