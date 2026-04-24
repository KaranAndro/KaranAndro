#include "changepasswordprocessor.h"

ChangePasswordProcessor::ChangePasswordProcessor()
{

}

void ChangePasswordProcessor::setChangePasswordStatus(int changePasswordStatus)
{
    m_changePasswordStatus = changePasswordStatus;
}

int ChangePasswordProcessor::getChangePasswordStatus()
{
    return m_changePasswordStatus;
}

void ChangePasswordProcessor::setLastRequestStatusCode(int r_status)
{
    lastRwquestStatusCode = r_status;
}

int ChangePasswordProcessor::getLastRequestStatusCode()
{
    return lastRwquestStatusCode;
}


void ChangePasswordProcessor::handleAPIResponse(QNetworkReply *reply)
{
    //get data in Qbyte array
    QByteArray bytes = reply->readAll();
    QString str = QString::fromUtf8(bytes.data(), bytes.size());
    qDebug() << bytes;
    qDebug() << "Str" << str;
    if(str == "{\"status_code\":0}")
    {
        setChangePasswordStatus(1);
    }
    else{
        setChangePasswordStatus(0);
    }



    //get data in json format
    qDebug() << "From Change password API PROCESSOR";
    QJsonParseError parseError;
    QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) {
        qWarning() << "ChangePasswordProcessor JSON parse error:" << parseError.errorString();
        return;
    }
    QJsonObject jsonObjResponse = jsonResponse.object();
    QString statStr = jsonObjResponse.value(jsonKeyMessageStatus).toString();
    //setChangePasswordStatus(statStr);
    qDebug() << "statStr :" << statStr;

    setLastRequestStatusCode( reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt());
    qDebug() << QVariant(getLastRequestStatusCode()).toString();

    if(getLastRequestStatusCode() == 302)
    {
        return;
    }
    emit dataReady("changePasswordProcessor");
}


