#ifndef AEROGEOCODINGPROCESSOR_H
#define AEROGEOCODINGPROCESSOR_H

#include <QtLocation/QGeoServiceProvider>
#include <QtLocation/QGeoCodingManagerEngine>
#include <QtLocation/QGeoCodeReply>
#include <QElapsedTimer>

QT_BEGIN_NAMESPACE

class QNetworkAccessManager;

class AeroGeoCodingProcessor : public QGeoCodingManagerEngine
{
    Q_OBJECT

public:
    AeroGeoCodingProcessor(const QVariantMap &parameters, QGeoServiceProvider::Error *error, QString *errorString);
    ~AeroGeoCodingProcessor();

    QGeoCodeReply* geocode          (const QGeoAddress &address, const QGeoShape &bounds) Q_DECL_OVERRIDE;
    QGeoCodeReply* geocode          (const QString &address, int limit, int offset, const QGeoShape &bounds) Q_DECL_OVERRIDE;
    QGeoCodeReply* reverseGeocode   (const QGeoCoordinate &coordinate, const QGeoShape &bounds) Q_DECL_OVERRIDE;

private Q_SLOTS:
    void replyFinished  ();
    void replyError     (QGeoCodeReply::Error errorCode, const QString &errorString);

private:
    QNetworkAccessManager *m_networkManager;
    QByteArray m_userAgent;
    QElapsedTimer m_rateLimiter;
};

QT_END_NAMESPACE

#endif // AEROGEOCODINGPROCESSOR_H
