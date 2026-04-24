#ifndef AEROGEOCODERESPONSE_H
#define AEROGEOCODERESPONSE_H

#include <QtNetwork/QNetworkReply>
#include <QtLocation/QGeoCodeReply>

class AeroGeoCodeResponse : public QGeoCodeReply
{
    Q_OBJECT

public:
    explicit AeroGeoCodeResponse(QNetworkReply *reply, QObject *parent = 0);
    ~AeroGeoCodeResponse();

    void abort();
    void setRateLimitedError(const QString &errorMessage);

private Q_SLOTS:
    void networkReplyFinished();
    void networkReplyError(QNetworkReply::NetworkError error);

private:
    QNetworkReply *m_reply;
};

#endif // AEROGEOCODERESPONSE_H
