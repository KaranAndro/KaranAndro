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
    QJsonParseError parseError;
    QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) {
        qWarning() << "UserProfileProcessor JSON parse error:" << parseError.errorString();
        return;
    }
    QJsonObject jsonObject = jsonResponse.object();
    if (!jsonObject.contains("user") || !jsonObject.value("user").isObject()) {
        qWarning() << "UserProfileProcessor schema validation failed: missing user object";
        return;
    }

    const QJsonObject userObject = jsonObject.value("user").toObject();
    m_emailId = userObject.value("username").toString();
    m_firstName = userObject.value("first_name").toString();
    m_lastName = userObject.value("last_name").toString();
    m_phoneNumber = userObject.value("phone").toString();
    m_companyName = userObject.value("organization_name").toString();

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


