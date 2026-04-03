#ifndef FLIGHTNOTIFICATIONLIST_H
#define FLIGHTNOTIFICATIONLIST_H

#include <QObject>
#include <qdir.h>
#include <qfile.h>
#include <qdebug.h>
#include <qjsonarray.h>
#include <qjsonobject.h>
#include <qjsonvalue.h>
#include <qjsondocument.h>
#include <qdatetime.h>
#include <QQmlProperty>
#include <QQuickItem>
#include <QAbstractListModel>
#include <FlightLogs/NotificationModule/notificationlistdata.h>
class FlightNotificationList : public QAbstractListModel
{
    Q_OBJECT
    Q_ENUMS(MyRoles)
     QList<NotificationListData>m_flightNotificationsList;
public:
         enum MyRoles {
             LogDroneId,
             LogDroneName,
             LogTypeRole = Qt::UserRole + 1,
             LogFlightId,
             LogTextRole,
             DateTimeRole
         };
         QHash<int,QByteArray> roleNames() const override {
             return { {LogDroneId, "logDroneId"},
                 { LogDroneName, "logDroneName" },
                 { LogTypeRole, "logType" },
                 { LogFlightId, "logFlightId" },
                 { LogTextRole, "logText" },
                  { DateTimeRole, "flightDateTime" },
             };
         }

         static FlightNotificationList *m_instance;
     explicit FlightNotificationList(QObject *parent = nullptr);
         static FlightNotificationList *getInstance();
         static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}


            Q_INVOKABLE  bool addAsset(QString, QString,QString,QString,QString,QString,const QString &name);//Q_INVOKABLE
             bool createAsset(QString, QString, QString,QString,QString,QString, const QString &name);
             int rowCount(const QModelIndex &parent = QModelIndex()) const override;
             bool setData(const QModelIndex &index, const QVariant &value, int role) override;
             QVariant data(const QModelIndex & index, int role = Qt::DisplayRole) const override;
             Q_INVOKABLE void clearListData();
};
#endif // FLIGHTNOTIFICATIONLIST_H
