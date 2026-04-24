#ifndef SELECTPLANBACKEND_H
#define SELECTPLANBACKEND_H

#include <QObject>
#include <QQmlProperty>
#include <QQuickItem>
#include <qjsonarray.h>
#include <qjsonobject.h>
#include <qjsonvalue.h>
#include <qjsondocument.h>
#include <ProjectModule/PlanModule/selectplanmodel.h>

class SelectPlanBackend : public QObject
{
    Q_OBJECT
    Q_DISABLE_COPY(SelectPlanBackend)

    Q_PROPERTY(QList<QObject *> dataList READ dataList NOTIFY dataListPropertyChanged)

private:
    QList<QObject*> m_dataList;

    static SelectPlanBackend *m_instance;
public:

    QJsonObject m_projDetailsObj;
    QList<QObject*> m_searchedDataList;
    QList<QObject*> m_totalPlanList;
    QList<QObject *> dataList();
    QString m_planName;
    QString m_plan;
    QString m_projectName;
    QString m_projectPath;
    int m_planStatusFlag = 0;
    int m_isNewProjectFlag = 0;

    explicit SelectPlanBackend(QObject *parent = nullptr);

    Q_INVOKABLE void addPlanIntoList(QString name,QString updateTime,QString duration,QString vehicleType,QString filePath, QString planType,QString remarkStatus);
    Q_INVOKABLE void addNewPlan(QString name,QString updateTime,QString duration,QString vehicleType,QString filePath, QString planType,QString remarkStatus);
    Q_INVOKABLE void setPlanName(QString planName);
    Q_INVOKABLE void clearPlanList();
    Q_INVOKABLE QString getPlanName();
    Q_INVOKABLE QString getCurrentProjectPlanName();
    Q_INVOKABLE void setPlanStatus(int planStatusFlag);
    Q_INVOKABLE int getPlanStatus();
    Q_INVOKABLE QString getProjectName();
    Q_INVOKABLE void setProjectName(QString projectName);
    Q_INVOKABLE QString getClientName();
    Q_INVOKABLE void setPlan(QString planName);
    Q_INVOKABLE QString getPlan();
    Q_INVOKABLE void addSearchedPlanIntoList(QString name,QString updateTime,QString duration,QString vehicleType,QString filePath,QString planType,QString remarkStatus);

    Q_INVOKABLE void setnewProjectFlag(int newProjectFlag);
    Q_INVOKABLE int getNewProjectFlag();
    Q_INVOKABLE int getPlanListCount();
    Q_INVOKABLE void loadAllPlans();

    static SelectPlanBackend *getInstance();
    static QObject* getInstance(QQmlEngine *engine, QJSEngine *scriptEngine){Q_UNUSED(engine);Q_UNUSED(scriptEngine);return getInstance();}

    static bool CompareDateAndTimeLatestFirst( QObject * , QObject * );
    static bool CompareDateAndTimeLatestLast( QObject * , QObject * );

signals:
    void dataListPropertyChanged();

};

#endif // SELECTPLANBACKEND_H
