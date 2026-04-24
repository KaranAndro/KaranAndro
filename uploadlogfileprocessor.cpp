#include "apiProcessors/uploadlogfileprocessor.h"

uploadLogFileProcessor::uploadLogFileProcessor()
{

}

void uploadLogFileProcessor::setLastRequestStatusCode(int recv_lastRwquestStatusCode)
{
    lastRequestStatusCode = recv_lastRwquestStatusCode;
}

int uploadLogFileProcessor::getLastRequestStatusCode()
{
    return lastRequestStatusCode;
}

void uploadLogFileProcessor::handleAPIResponse(QNetworkReply *reply)
{
    //get data in Qbyte array
//    QByteArray bytes = reply->readAll();
//    QString str = QString::fromUtf8(bytes.data(), bytes.size());
//        qDebug() << bytes;

    //get data in json format
    QString strReply = (QString)reply->readAll();
    QJsonParseError parseError;
    QJsonDocument jsonResponse = QJsonDocument::fromJson(strReply.toUtf8(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) {
        qWarning() << "uploadLogFileProcessor JSON parse error:" << parseError.errorString();
        return;
    }

    setLastRequestStatusCode( reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt());
    qDebug() << QVariant(getLastRequestStatusCode()).toString();

    if(getLastRequestStatusCode() == 302)
    {
        return;
    }
    emit dataReady("");
    qDebug() << "From ASSIGN UUID PROCESSOR";
}
