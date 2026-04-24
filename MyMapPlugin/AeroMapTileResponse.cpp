#include "AeroMapTileResponse.h"
#include <QCryptographicHash>

QT_BEGIN_NAMESPACE
AeroTileMapResponse::AeroTileMapResponse(
        QNetworkReply *reply,
        const QGeoTileSpec &spec,
        const QString &imageFormat,
        QObject *parent)
    :QGeoTiledMapReply(spec, parent)
{
    if (!reply) {
        setError(UnknownError, QStringLiteral("Null reply"));
        return;
    }
    connect(reply, SIGNAL(finished()), this, SLOT(networkReplyFinished()));
    connect(reply, SIGNAL(error(QNetworkReply::NetworkError)),
            this, SLOT(networkReplyError(QNetworkReply::NetworkError)));
    connect(this, &QGeoTiledMapReply::aborted, reply, &QNetworkReply::abort);
    connect(this, &QObject::destroyed, reply, &QObject::deleteLater);
    setMapImageFormat(imageFormat);
}

void AeroTileMapResponse::networkReplyFinished()
{
    QNetworkReply *reply = static_cast<QNetworkReply *>(sender());
    reply->deleteLater();

    if (reply->error() != QNetworkReply::NoError) // Already handled in networkReplyError
        return;

    const QByteArray payload = reply->readAll();
    const QByteArray expectedSha256 = reply->rawHeader("X-Content-SHA256").trimmed().toLower();
    if (!expectedSha256.isEmpty()) {
        const QByteArray actualSha256 = QCryptographicHash::hash(payload, QCryptographicHash::Sha256).toHex().toLower();
        if (actualSha256 != expectedSha256) {
            setError(QGeoTiledMapReply::CommunicationError, QStringLiteral("Tile integrity check failed"));
            return;
        }
    }

    setMapImageData(payload);
    setFinished(true);
}

void AeroTileMapResponse::networkReplyError(QNetworkReply::NetworkError error)
{
    QNetworkReply *reply = static_cast<QNetworkReply *>(sender());
    reply->deleteLater();
    if (error == QNetworkReply::OperationCanceledError)
        setFinished(true);
    else
        setError(QGeoTiledMapReply::CommunicationError, reply->errorString());
    // Customized pictures can be returned here
}

QT_END_NAMESPACE
