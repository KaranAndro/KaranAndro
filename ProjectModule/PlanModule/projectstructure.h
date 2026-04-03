#ifndef PROJECTSTRUCTURE_H
#define PROJECTSTRUCTURE_H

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
#include <QPixmap>
#include <QTimer>
#include <QDateTime>
#include <QString>
#include <time.h>
#include <qscreen.h>
//#include "flightstatestics.h"
#include "MissionManager/Mission/MissionUpload/flightstatestics.h"
#include "qdesktopwidget.h"
#include <QAbstractListModel>
#include <QGeoCoordinate>
#include <QGeoPath>
#include "MissionManager/Mission/MissionMarker/mylistitem.h"
#include "RPAConf/settingshandler.h"
#include "KML/kmlfilecontroller.h"


class ProjectStructure : public QObject
{
    Q_OBJECT
    Q_DISABLE_COPY(ProjectStructure)

private:
    static ProjectStructure *m_instance;

public:
    QJsonObject rootObject;
    QJsonArray rootObject1;
    QJsonObject rootObject2;
    QJsonArray rootObject3;
    QPixmap originalPixmap;
    QString m_Path;
    QString m_ClientName;
    QString m_PlanName;
    QList<QString>m_ProjectNames;
    QList<QString>m_totalProjectNames;
    QString m_tempDirectoryName ;
    int m_OverAllCompletedFlights = 0;
    int m_OverAllPlanedFlights = 0;
    int m_projectIndex;
    QString m_projectName;
    QString m_kmlFilePath;
    QString m_kmlFenceFilePath;
    int m_ComplatedFlightsCount;
    int m_plannedFlightsCount;
    int m_ComplatedFlightsCountPlans;
    int m_plannedFlightsCountPlans;
    double m_TotalFlightMinutes;
    QString m_flightId;
    QString m_clientNameFromGenaralSetFile;
    QString m_projCreateDateTimeFromGeneralSetFile;
    int m_projectCurrentIndex = 0;

    KMLFileController m_kmlFileController;

    explicit ProjectStructure(QObject *parent = nullptr);

    Q_INVOKABLE void createWorkspaceDirectory();
    Q_INVOKABLE int createProjectDirectoryPlan(QString planName);
    Q_INVOKABLE int createPlan1(QString projectName, QString planName);
    Q_INVOKABLE void setFlightId(QString);
    Q_INVOKABLE QString getFlightId();
    Q_INVOKABLE QString getFlightIdForExistingPlan();
    Q_INVOKABLE QString getPlanPath();
    Q_INVOKABLE QString getDGCSfencePath();
    Q_INVOKABLE QString getGeofencePath();
    Q_INVOKABLE QString getObsGeofencePath();
    Q_INVOKABLE QString getPlanDirectoryPath();
    Q_INVOKABLE QString getMissionStatisticsPath();
    Q_INVOKABLE QString getRallyPointPath();
    Q_INVOKABLE void loadSearchedPlans(QString text);
    Q_INVOKABLE void loadAllPlans();
    Q_INVOKABLE QString getProjectName();
    Q_INVOKABLE bool isFileExists(QString filePath);
    Q_INVOKABLE void deletProject(int projectIndex);
    Q_INVOKABLE void deletPlan(QString planName);
    Q_INVOKABLE bool isManualPlanCreate();
    Q_INVOKABLE void createPlan(QString planName);
    Q_INVOKABLE void saveKMLFileIntoProject(QString planName,const QString& selectedPath);
    void setKMLFilePath(QString);
    Q_INVOKABLE QString getKMLFilePath();
    void setKMLFenceFilePath(QString);
    Q_INVOKABLE QString getKMLFenceFilePath();


    static ProjectStructure *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}
    void removeEmptyDirectory(const QString &dirPath);
signals:

public slots:
};

#endif // PROJECTSTRUCTURE_H
