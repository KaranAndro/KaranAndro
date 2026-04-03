#include "forgotpasswordprocessor.h"



ForgotPasswordProcessor::ForgotPasswordProcessor()
{

}

void ForgotPasswordProcessor::setForgotPasswordStatus(QString forgotPasswordStatus)
{
    m_forgotPasswordStatus = forgotPasswordStatus;
}

QString ForgotPasswordProcessor::getForgotPasswordStatus()
{
    return m_forgotPasswordStatus;
}

void ForgotPasswordProcessor::setLastRequestStatusCode(int r_status)
{
    lastRwquestStatusCode = r_status;
}

int ForgotPasswordProcessor::getLastRequestStatusCode()
{
    return lastRwquestStatusCode;
}


void ForgotPasswordProcessor::handleAPIResponse(QNetworkReply *reply)
{
    //get data in Qbyte array
    QByteArray bytes = reply->readAll();
    QString str = QString::fromUtf8(bytes.data(), bytes.size());
    qDebug() << bytes;

    //get data in json format
    QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8());
    QJsonObject jsonObjResponse = jsonResponse.object();
    QString statStr = jsonObjResponse.value(jsonKeyMessageStatus).toString();
    setForgotPasswordStatus(statStr);
    qDebug() << "statStr :" << statStr;

    setLastRequestStatusCode( reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt());
    qDebug() << QVariant(getLastRequestStatusCode()).toString();

    if(getLastRequestStatusCode() == 302)
    {
        return;
    }
    emit dataReady("forgotPasswordProcessor");
    qDebug() << "From Forgot password API PROCESSOR";
}


