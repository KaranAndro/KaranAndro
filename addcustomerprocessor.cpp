#include "addcustomerprocessor.h"

addCustomerProcessor::addCustomerProcessor()
{

}

void addCustomerProcessor::setAddCustomerStatus(QString addCustomerStatus)
{
    m_addCustomerStatus = addCustomerStatus;
}

QString addCustomerProcessor::getAddCustomerStatus()
{
    return m_addCustomerStatus;
}

void addCustomerProcessor::setLastRequestStatusCode(int r_status)
{
    lastRwquestStatusCode = r_status;
}

int addCustomerProcessor::getLastRequestStatusCode()
{
    return lastRwquestStatusCode;
}


void addCustomerProcessor::handleAPIResponse(QNetworkReply *reply)
{
    //get data in Qbyte array
    QByteArray bytes = reply->readAll();
    QString str = QString::fromUtf8(bytes.data(), bytes.size());
    qDebug() << bytes;

    //get data in json format
    QJsonParseError parseError;
    QJsonDocument jsonResponse = QJsonDocument::fromJson(str.toUtf8(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !jsonResponse.isObject()) {
        qWarning() << "addCustomerProcessor JSON parse error:" << parseError.errorString();
        return;
    }
    QJsonObject jsonObjResponse = jsonResponse.object();
    QString statStr = jsonObjResponse.value(jsonKeyMessageStatus).toString();
    setAddCustomerStatus(statStr);
    qDebug() << "statStr :" << statStr;

    setLastRequestStatusCode( reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt());
    qDebug() << QVariant(getLastRequestStatusCode()).toString();

    if(getLastRequestStatusCode() == 302)
    {
        return;
    }
    emit dataReady("addCustomerProcessor");
    qDebug() << "From ADDCUSTOMER API PROCESSOR";
}

